package com.moim.meetup;

public record MeetupActionResponse(
        Long meetupId,
        long participantCount,
        Integer remainingSlots,
        MeetupStatus status
) {
}
