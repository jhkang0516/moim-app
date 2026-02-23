package com.moim.meetup;

import java.util.List;

public record MyMeetupsResponse(
        List<MeetupSummaryResponse> createdMeetups,
        List<MeetupSummaryResponse> joinedMeetups,
        List<MeetupSummaryResponse> pastMeetups
) {
}
