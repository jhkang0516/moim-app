package com.moim.review;

import com.moim.meetup.MeetupParticipantRepository;
import com.moim.meetup.MeetupRepository;
import com.moim.user.AppUserRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class ReviewServiceTest {

    @Mock
    private MeetupRepository meetupRepository;
    @Mock
    private MeetupParticipantRepository meetupParticipantRepository;
    @Mock
    private AppUserRepository appUserRepository;
    @Mock
    private MeetupReviewRepository meetupReviewRepository;
    @Mock
    private UserReviewRepository userReviewRepository;

    @InjectMocks
    private ReviewService reviewService;

    @Test
    void writeMeetupReview() {
    }

    @Test
    void getMeetupReviews() {
    }

    @Test
    void writeUserReview() {
    }

    @Test
    void getUserReviews() {
    }

    @Test
    void getMeetupRatingSummary() {
    }

    @Test
    void getUserRatingSummary() {
    }
}
