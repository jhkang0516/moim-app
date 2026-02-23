package com.moim.meetup;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface MeetupParticipantRepository extends JpaRepository<MeetupParticipant, Long> {

    boolean existsByMeetupIdAndUserId(Long meetupId, Long userId);

    Optional<MeetupParticipant> findByMeetupIdAndUserId(Long meetupId, Long userId);

    @Query("select count(mp) from MeetupParticipant mp where mp.meetup.id = :meetupId")
    long countByMeetupId(@Param("meetupId") Long meetupId);

    @Query("select mp from MeetupParticipant mp join fetch mp.user where mp.meetup.id = :meetupId order by mp.joinedAt asc")
    List<MeetupParticipant> findByMeetupIdWithUser(@Param("meetupId") Long meetupId);
}
