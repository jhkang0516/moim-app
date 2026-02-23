package com.moim.review;

import com.moim.common.ApiException;
import com.moim.common.ErrorCode;
import com.moim.meetup.Meetup;
import com.moim.meetup.MeetupParticipantRepository;
import com.moim.meetup.MeetupRepository;
import com.moim.user.AppUser;
import com.moim.user.AppUserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class ReviewService {

    private final MeetupRepository meetupRepository;
    private final MeetupParticipantRepository meetupParticipantRepository;
    private final AppUserRepository appUserRepository;
    private final MeetupReviewRepository meetupReviewRepository;
    private final UserReviewRepository userReviewRepository;

    public ReviewService(
            MeetupRepository meetupRepository,
            MeetupParticipantRepository meetupParticipantRepository,
            AppUserRepository appUserRepository,
            MeetupReviewRepository meetupReviewRepository,
            UserReviewRepository userReviewRepository
    ) {
        this.meetupRepository = meetupRepository;
        this.meetupParticipantRepository = meetupParticipantRepository;
        this.appUserRepository = appUserRepository;
        this.meetupReviewRepository = meetupReviewRepository;
        this.userReviewRepository = userReviewRepository;
    }

    @Transactional
    public ReviewItemResponse writeMeetupReview(Long reviewerId, Long meetupId, ReviewWriterRequest request) {
        Meetup meetup = meetupRepository.findById(meetupId)
                .orElseThrow(() -> new ApiException(ErrorCode.MEETUP_NOT_FOUND));

        validateMeetupReviewEligibility(reviewerId, meetup);

        AppUser reviewer = appUserRepository.findById(reviewerId)
                .orElseThrow(() -> new ApiException(ErrorCode.USER_NOT_FOUND));

        MeetupReview review = meetupReviewRepository.findByMeetupIdAndReviewerId(meetupId, reviewerId)
                .map(existing -> {
                    existing.update(request.rating(), normalizeComment(request.comment()));
                    return existing;
                })
                .orElseGet(() -> new MeetupReview(meetup, reviewer, request.rating(), normalizeComment(request.comment())));

        MeetupReview saved = meetupReviewRepository.save(review);
        return toMeetupReviewItem(saved);
    }

    @Transactional(readOnly = true)
    public ReviewListResponse getMeetupReviews(Long meetupId) {
        meetupRepository.findById(meetupId)
                .orElseThrow(() -> new ApiException(ErrorCode.MEETUP_NOT_FOUND));

        List<ReviewItemResponse> items = meetupReviewRepository.findByMeetupIdWithReviewer(meetupId)
                .stream()
                .map(this::toMeetupReviewItem)
                .toList();

        RatingSummary summary = getMeetupRatingSummary(meetupId);
        return new ReviewListResponse(summary.averageRating(), summary.reviewCount(), items);
    }

    @Transactional
    public ReviewItemResponse writeUserReview(Long reviewerId, Long revieweeId, UserReviewWriteRequest request) {
        if (reviewerId.equals(revieweeId)) {
            throw new ApiException(ErrorCode.REVIEW_SELF_NOT_ALLOWED);
        }

        AppUser reviewer = appUserRepository.findById(reviewerId)
                .orElseThrow(() -> new ApiException(ErrorCode.USER_NOT_FOUND));

        AppUser reviewee = appUserRepository.findById(revieweeId)
                .orElseThrow(() -> new ApiException(ErrorCode.USER_NOT_FOUND));

        Meetup meetup = meetupRepository.findById(request.meetupId())
                .orElseThrow(() -> new ApiException(ErrorCode.MEETUP_NOT_FOUND));

        validateMeetupReviewEligibility(reviewerId, meetup);
        if (!meetupParticipantRepository.existsByMeetupIdAndUserId(meetup.getId(), revieweeId)) {
            throw new ApiException(ErrorCode.REVIEW_TARGET_NOT_PARTICIPANT);
        }

        UserReview review = userReviewRepository.findByRevieweeIdAndReviewerIdAndMeetupId(revieweeId, reviewerId, meetup.getId())
                .map(existing -> {
                    existing.update(request.rating(), normalizeComment(request.comment()));
                    return existing;
                })
                .orElseGet(() -> new UserReview(reviewee, reviewer, meetup, request.rating(), normalizeComment(request.comment())));

        UserReview saved = userReviewRepository.save(review);
        return toUserReviewItem(saved);
    }

    @Transactional(readOnly = true)
    public ReviewListResponse getUserReviews(Long revieweeId) {
        appUserRepository.findById(revieweeId)
                .orElseThrow(() -> new ApiException(ErrorCode.USER_NOT_FOUND));

        List<ReviewItemResponse> items = userReviewRepository.findByRevieweeIdWithReviewerAndMeetup(revieweeId)
                .stream()
                .map(this::toUserReviewItem)
                .toList();

        RatingSummary summary = getUserRatingSummary(revieweeId);
        return new ReviewListResponse(summary.averageRating(), summary.reviewCount(), items);
    }

    @Transactional(readOnly = true)
    public RatingSummary getMeetupRatingSummary(Long meetupId) {
        Double averageRaw = meetupReviewRepository.getMeetupAverageRating(meetupId);
        double average = averageRaw == null ? 0.0 : averageRaw;
        long count = meetupReviewRepository.countByMeetupId(meetupId);
        return new RatingSummary(roundOneDecimal(average), count);
    }

    @Transactional(readOnly = true)
    public RatingSummary getUserRatingSummary(Long userId) {
        Double averageRaw = userReviewRepository.getUserAverageRating(userId);
        double average = averageRaw == null ? 0.0 : averageRaw;
        long count = userReviewRepository.countByRevieweeId(userId);
        return new RatingSummary(roundOneDecimal(average), count);
    }

    private void validateMeetupReviewEligibility(Long reviewerId, Meetup meetup) {
        if (meetup.getStartAt().isAfter(LocalDateTime.now())) {
            throw new ApiException(ErrorCode.REVIEW_NOT_ALLOWED_YET);
        }

        if (!meetupParticipantRepository.existsByMeetupIdAndUserId(meetup.getId(), reviewerId)) {
            throw new ApiException(ErrorCode.MEETUP_NOT_PARTICIPANT);
        }
    }

    private ReviewItemResponse toMeetupReviewItem(MeetupReview review) {
        return new ReviewItemResponse(
                review.getId(),
                review.getRating(),
                review.getComment(),
                review.getReviewer().getId(),
                review.getReviewer().getNickname(),
                review.getMeetup().getId(),
                review.getMeetup().getTitle(),
                review.getCreatedAt(),
                review.getUpdatedAt()
        );
    }

    private ReviewItemResponse toUserReviewItem(UserReview review) {
        return new ReviewItemResponse(
                review.getId(),
                review.getRating(),
                review.getComment(),
                review.getReviewer().getId(),
                review.getReviewer().getNickname(),
                review.getMeetup().getId(),
                review.getMeetup().getTitle(),
                review.getCreatedAt(),
                review.getUpdatedAt()
        );
    }

    private String normalizeComment(String comment) {
        if (comment == null) {
            return null;
        }
        String normalized = comment.trim();
        return normalized.isEmpty() ? null : normalized;
    }

    private double roundOneDecimal(double value) {
        return Math.round(value * 10.0) / 10.0;
    }
}
