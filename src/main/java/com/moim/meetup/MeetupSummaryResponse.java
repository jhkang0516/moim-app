package com.moim.meetup;

import java.time.LocalDateTime;

public record MeetupSummaryResponse(
        Long meetupId,
        String title,
        ActivityCategory activityCategory,
        String locationName,
        LocalDateTime startAt,
        long participantCount,
        Integer remainingSlots,
        MeetupStatus status,
        String hostNickname
) {
}
