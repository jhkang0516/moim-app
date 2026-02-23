package com.moim.review;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface UserReviewRepository extends JpaRepository<UserReview, Long> {

    Optional<UserReview> findByRevieweeIdAndReviewerIdAndMeetupId(Long revieweeId, Long reviewerId, Long meetupId);

    @Query("""
            select ur from UserReview ur
            join fetch ur.reviewer
            join fetch ur.meetup
            where ur.reviewee.id = :revieweeId
            order by ur.updatedAt desc
            """)
    List<UserReview> findByRevieweeIdWithReviewerAndMeetup(@Param("revieweeId") Long revieweeId);

    @Query("select coalesce(avg(ur.rating), 0) from UserReview ur where ur.reviewee.id = :revieweeId")
    Double getUserAverageRating(@Param("revieweeId") Long revieweeId);

    @Query("select count(ur) from UserReview ur where ur.reviewee.id = :revieweeId")
    long countByRevieweeId(@Param("revieweeId") Long revieweeId);
}
