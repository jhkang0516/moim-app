package com.moim.meetup;

import com.moim.common.ApiException;
import com.moim.common.ErrorCode;
import com.moim.review.RatingSummary;
import com.moim.review.ReviewService;
import com.moim.user.AppUser;
import com.moim.user.AppUserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Comparator;
import java.util.List;

@Service
public class MeetupService {

    private final MeetupRepository meetupRepository;
    private final MeetupParticipantRepository meetupParticipantRepository;
    private final AppUserRepository appUserRepository;
    private final ReviewService reviewService;

    public MeetupService(
            MeetupRepository meetupRepository,
            MeetupParticipantRepository meetupParticipantRepository,
            AppUserRepository appUserRepository,
            ReviewService reviewService
    ) {
        this.meetupRepository = meetupRepository;
        this.meetupParticipantRepository = meetupParticipantRepository;
        this.appUserRepository = appUserRepository;
        this.reviewService = reviewService;
    }

    @Transactional(readOnly = true)
    public List<MeetupSummaryResponse> listHomeMeetups(
            HomeTimeFilter time,
            ActivityCategory category,
            Double userLat,
            Double userLng,
            Double distanceKm
    ) {
        boolean hasAnyDistanceParam = userLat != null || userLng != null || distanceKm != null;
        boolean hasAllDistanceParam = userLat != null && userLng != null && distanceKm != null;
        if (hasAnyDistanceParam && !hasAllDistanceParam) {
            throw new ApiException(ErrorCode.INVALID_INPUT, "userLat, userLng, distanceKm must be provided together");
        }

        LocalDateTime now = LocalDateTime.now();
        LocalDateTime fromAt = now;
        LocalDateTime toAt = null;

        if (time == HomeTimeFilter.NOW) {
            toAt = now.plusHours(2);
        } else if (time == HomeTimeFilter.TODAY) {
            toAt = LocalDate.now().atTime(23, 59, 59);
        }

        List<Meetup> meetups = meetupRepository.findHomeFeed(category, fromAt, toAt);

        if (userLat != null && userLng != null && distanceKm != null) {
            meetups = meetups.stream()
                    .filter(meetup -> isWithinDistance(meetup, userLat, userLng, distanceKm))
                    .toList();
        }

        return meetups.stream()
                .map(this::toSummary)
                .toList();
    }

    @Transactional
    public MeetupDetailResponse createMeetup(Long userId, CreateMeetupRequest request) {
        if (request.startAt().isBefore(LocalDateTime.now())) {
            throw new ApiException(ErrorCode.INVALID_INPUT, "startAt must be in the future");
        }

        if ((request.latitude() == null) != (request.longitude() == null)) {
            throw new ApiException(ErrorCode.INVALID_INPUT, "latitude and longitude must be provided together");
        }

        AppUser host = appUserRepository.findById(userId)
                .orElseThrow(() -> new ApiException(ErrorCode.USER_NOT_FOUND));

        Meetup meetup = meetupRepository.save(new Meetup(
                request.title(),
                request.activityCategory(),
                request.locationName(),
                request.latitude(),
                request.longitude(),
                request.startAt(),
                request.maxParticipants(),
                request.description(),
                host
        ));

        meetupParticipantRepository.save(new MeetupParticipant(meetup, host));

        return getMeetupDetail(userId, meetup.getId());
    }

    @Transactional(readOnly = true)
    public MeetupDetailResponse getMeetupDetail(Long userId, Long meetupId) {
        Meetup meetup = meetupRepository.findByIdWithHost(meetupId)
                .orElseThrow(() -> new ApiException(ErrorCode.MEETUP_NOT_FOUND));

        List<MeetupParticipant> participants = meetupParticipantRepository.findByMeetupIdWithUser(meetupId);
        long participantCount = participants.size();
        boolean joinedByMe = participants.stream().anyMatch(p -> p.getUser().getId().equals(userId));
        RatingSummary meetupRating = reviewService.getMeetupRatingSummary(meetupId);

        return new MeetupDetailResponse(
                meetup.getId(),
                meetup.getTitle(),
                meetup.getActivityCategory(),
                meetup.getLocationName(),
                meetup.getLatitude(),
                meetup.getLongitude(),
                meetup.getStartAt(),
                meetup.getMaxParticipants(),
                meetup.getDescription(),
                resolveStatus(meetup, participantCount),
                new MeetupDetailResponse.HostSummary(meetup.getHost().getId(), meetup.getHost().getNickname()),
                participants.stream()
                        .sorted(Comparator.comparing(MeetupParticipant::getJoinedAt))
                        .map(p -> new MeetupDetailResponse.ParticipantSummary(p.getUser().getId(), p.getUser().getNickname()))
                        .toList(),
                participantCount,
                remainingSlots(meetup.getMaxParticipants(), participantCount),
                joinedByMe,
                meetupRating
        );
    }

    @Transactional
    public MeetupActionResponse joinMeetup(Long userId, Long meetupId) {
        Meetup meetup = meetupRepository.findByIdForUpdate(meetupId)
                .orElseThrow(() -> new ApiException(ErrorCode.MEETUP_NOT_FOUND));

        if (meetup.getStartAt().isBefore(LocalDateTime.now())) {
            throw new ApiException(ErrorCode.MEETUP_ALREADY_STARTED);
        }

        if (meetup.getStatus() == MeetupStatus.CLOSED) {
            throw new ApiException(ErrorCode.MEETUP_CLOSED);
        }

        if (meetupParticipantRepository.existsByMeetupIdAndUserId(meetupId, userId)) {
            throw new ApiException(ErrorCode.ALREADY_JOINED);
        }

        long participantCount = meetupParticipantRepository.countByMeetupId(meetupId);

        if (meetup.getMaxParticipants() != null && participantCount >= meetup.getMaxParticipants()) {
            meetup.markFull();
            throw new ApiException(ErrorCode.MEETUP_FULL);
        }

        AppUser user = appUserRepository.findById(userId)
                .orElseThrow(() -> new ApiException(ErrorCode.USER_NOT_FOUND));

        meetupParticipantRepository.save(new MeetupParticipant(meetup, user));
        participantCount++;

        syncCapacityStatus(meetup, participantCount);

        return new MeetupActionResponse(
                meetup.getId(),
                participantCount,
                remainingSlots(meetup.getMaxParticipants(), participantCount),
                meetup.getStatus()
        );
    }

    @Transactional
    public MeetupActionResponse leaveMeetup(Long userId, Long meetupId) {
        Meetup meetup = meetupRepository.findByIdForUpdate(meetupId)
                .orElseThrow(() -> new ApiException(ErrorCode.MEETUP_NOT_FOUND));

        if (meetup.getHost().getId().equals(userId)) {
            throw new ApiException(ErrorCode.CANNOT_LEAVE_HOST);
        }

        if (meetup.getStartAt().isBefore(LocalDateTime.now())) {
            throw new ApiException(ErrorCode.MEETUP_ALREADY_STARTED);
        }

        MeetupParticipant participant = meetupParticipantRepository.findByMeetupIdAndUserId(meetupId, userId)
                .orElseThrow(() -> new ApiException(ErrorCode.MEETUP_NOT_PARTICIPANT));

        meetupParticipantRepository.delete(participant);

        long participantCount = meetupParticipantRepository.countByMeetupId(meetupId);
        syncCapacityStatus(meetup, participantCount);

        return new MeetupActionResponse(
                meetup.getId(),
                participantCount,
                remainingSlots(meetup.getMaxParticipants(), participantCount),
                meetup.getStatus()
        );
    }

    @Transactional(readOnly = true)
    public MyMeetupsResponse getMyMeetups(Long userId) {
        LocalDateTime now = LocalDateTime.now();

        List<MeetupSummaryResponse> created = meetupRepository.findCreatedCurrent(userId, now)
                .stream()
                .map(this::toSummary)
                .toList();

        List<MeetupSummaryResponse> joined = meetupRepository.findJoinedCurrent(userId, now)
                .stream()
                .filter(meetup -> !meetup.getHost().getId().equals(userId))
                .map(this::toSummary)
                .toList();

        List<MeetupSummaryResponse> past = meetupRepository.findPastRelated(userId, now)
                .stream()
                .map(this::toSummary)
                .toList();

        return new MyMeetupsResponse(created, joined, past);
    }

    private MeetupSummaryResponse toSummary(Meetup meetup) {
        long participantCount = meetupParticipantRepository.countByMeetupId(meetup.getId());

        return new MeetupSummaryResponse(
                meetup.getId(),
                meetup.getTitle(),
                meetup.getActivityCategory(),
                meetup.getLocationName(),
                meetup.getStartAt(),
                participantCount,
                remainingSlots(meetup.getMaxParticipants(), participantCount),
                resolveStatus(meetup, participantCount),
                meetup.getHost().getNickname()
        );
    }

    private MeetupStatus resolveStatus(Meetup meetup, long participantCount) {
        if (meetup.getStatus() == MeetupStatus.CLOSED) {
            return MeetupStatus.CLOSED;
        }
        if (meetup.getMaxParticipants() != null && participantCount >= meetup.getMaxParticipants()) {
            return MeetupStatus.FULL;
        }
        return MeetupStatus.OPEN;
    }

    private void syncCapacityStatus(Meetup meetup, long participantCount) {
        if (meetup.getStatus() == MeetupStatus.CLOSED) {
            return;
        }
        if (meetup.getMaxParticipants() != null && participantCount >= meetup.getMaxParticipants()) {
            meetup.markFull();
        } else {
            meetup.markOpen();
        }
    }

    private Integer remainingSlots(Integer maxParticipants, long participantCount) {
        if (maxParticipants == null) {
            return null;
        }
        return Math.max(maxParticipants - (int) participantCount, 0);
    }

    private boolean isWithinDistance(Meetup meetup, double userLat, double userLng, double maxDistanceKm) {
        if (meetup.getLatitude() == null || meetup.getLongitude() == null) {
            return false;
        }

        double distance = haversineKm(userLat, userLng, meetup.getLatitude(), meetup.getLongitude());
        return distance <= maxDistanceKm;
    }

    private double haversineKm(double lat1, double lon1, double lat2, double lon2) {
        double r = 6371.0;
        double dLat = Math.toRadians(lat2 - lat1);
        double dLon = Math.toRadians(lon2 - lon1);

        double a = Math.sin(dLat / 2) * Math.sin(dLat / 2)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(dLon / 2) * Math.sin(dLon / 2);

        double c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        return r * c;
    }
}
