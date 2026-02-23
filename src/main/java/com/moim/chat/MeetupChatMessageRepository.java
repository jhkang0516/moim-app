package com.moim.chat;

import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface MeetupChatMessageRepository extends JpaRepository<MeetupChatMessage, Long> {

    @Query("""
            select m from MeetupChatMessage m
            join fetch m.sender
            where m.meetup.id = :meetupId
              and (:cursorId is null or m.id < :cursorId)
            order by m.id desc
            """)
    List<MeetupChatMessage> findPageByMeetupId(
            @Param("meetupId") Long meetupId,
            @Param("cursorId") Long cursorId,
            Pageable pageable
    );
}
