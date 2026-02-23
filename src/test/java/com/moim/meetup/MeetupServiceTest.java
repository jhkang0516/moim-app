package com.moim.meetup;

import com.moim.review.ReviewService;
import com.moim.user.AppUserRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class MeetupServiceTest {

    @Mock
    private MeetupRepository meetupRepository;
    @Mock
    private MeetupParticipantRepository meetupParticipantRepository;
    @Mock
    private AppUserRepository appUserRepository;
    @Mock
    private ReviewService reviewService;

    @InjectMocks
    private MeetupService meetupService;

    @Test
    void listHomeMeetups() {
    }

    @Test
    void createMeetup() {
    }

    @Test
    void getMeetupDetail() {
    }

    @Test
    void joinMeetup() {
    }

    @Test
    void leaveMeetup() {
    }

    @Test
    void getMyMeetups() {
    }
}
