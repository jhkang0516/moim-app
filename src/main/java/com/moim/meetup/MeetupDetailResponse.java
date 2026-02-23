package com.moim.meetup;

import com.moim.review.RatingSummary;

import java.time.LocalDateTime;
import java.util.List;

public record MeetupDetailResponse(
        Long meetupId,
        String title,
        ActivityCategory activityCategory,
        String locationName,
        Double latitude,
        Double longitude,
        LocalDateTime startAt,
        Integer maxParticipants,
        String description,
        MeetupStatus status,
        HostSummary host,
        List<ParticipantSummary> participants,
        long participantCount,
        Integer remainingSlots,
        boolean joinedByMe,
        RatingSummary meetupRating
) {
    public record HostSummary(Long userId, String nickname) {
    }

    public record ParticipantSummary(Long userId, String nickname) {
    }
}
