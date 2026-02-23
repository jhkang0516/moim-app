package com.moim.social;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface FollowRelationRepository extends JpaRepository<FollowRelation, Long> {

    boolean existsByFollowerIdAndFolloweeId(Long followerId, Long followeeId);

    Optional<FollowRelation> findByFollowerIdAndFolloweeId(Long followerId, Long followeeId);

    @Query("select fr from FollowRelation fr join fetch fr.followee where fr.follower.id = :userId order by fr.id desc")
    List<FollowRelation> findByFollowerIdWithFollowee(@Param("userId") Long userId);

    @Query("select fr from FollowRelation fr join fetch fr.follower where fr.followee.id = :userId order by fr.id desc")
    List<FollowRelation> findByFolloweeIdWithFollower(@Param("userId") Long userId);
}
