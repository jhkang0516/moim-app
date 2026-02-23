package com.moim.meetup;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import jakarta.persistence.LockModeType;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

public interface MeetupRepository extends JpaRepository<Meetup, Long> {

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select m from Meetup m where m.id = :id")
    Optional<Meetup> findByIdForUpdate(@Param("id") Long id);

    @Query("""
            select m from Meetup m
            join fetch m.host h
            where m.status <> com.moim.meetup.MeetupStatus.CLOSED
              and (:category is null or m.activityCategory = :category)
              and (:fromAt is null or m.startAt >= :fromAt)
              and (:toAt is null or m.startAt <= :toAt)
            order by m.startAt asc
            """)
    List<Meetup> findHomeFeed(
            @Param("category") ActivityCategory category,
            @Param("fromAt") LocalDateTime fromAt,
            @Param("toAt") LocalDateTime toAt
    );

    @Query("select m from Meetup m join fetch m.host where m.id = :id")
    Optional<Meetup> findByIdWithHost(@Param("id") Long id);

    @Query("""
            select m from Meetup m
            join fetch m.host
            where m.host.id = :userId
              and m.startAt >= :now
            order by m.startAt asc
            """)
    List<Meetup> findCreatedCurrent(@Param("userId") Long userId, @Param("now") LocalDateTime now);

    @Query("""
            select distinct m from MeetupParticipant mp
            join mp.meetup m
            join fetch m.host
            where mp.user.id = :userId
              and m.startAt >= :now
            order by m.startAt asc
            """)
    List<Meetup> findJoinedCurrent(@Param("userId") Long userId, @Param("now") LocalDateTime now);

    @Query("""
            select distinct m from MeetupParticipant mp
            join mp.meetup m
            join fetch m.host
            where mp.user.id = :userId
              and m.startAt < :now
            order by m.startAt desc
            """)
    List<Meetup> findPastRelated(@Param("userId") Long userId, @Param("now") LocalDateTime now);
}
