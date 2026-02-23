package com.moim.review;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface MeetupReviewRepository extends JpaRepository<MeetupReview, Long> {

    Optional<MeetupReview> findByMeetupIdAndReviewerId(Long meetupId, Long reviewerId);

    @Query("""
            select mr from MeetupReview mr
            join fetch mr.reviewer
            join fetch mr.meetup
            where mr.meetup.id = :meetupId
            order by mr.updatedAt desc
            """)
    List<MeetupReview> findByMeetupIdWithReviewer(@Param("meetupId") Long meetupId);

    @Query("select coalesce(avg(mr.rating), 0) from MeetupReview mr where mr.meetup.id = :meetupId")
    Double getMeetupAverageRating(@Param("meetupId") Long meetupId);

    @Query("select count(mr) from MeetupReview mr where mr.meetup.id = :meetupId")
    long countByMeetupId(@Param("meetupId") Long meetupId);
}
