package com.moim.social;

import com.moim.user.AppUser;
import jakarta.persistence.*;

import java.time.LocalDateTime;

@Entity
@Table(
        name = "follow_relations",
        uniqueConstraints = {
                @UniqueConstraint(name = "uk_follower_followee", columnNames = {"follower_id", "followee_id"})
        }
)
public class FollowRelation {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "follower_id", nullable = false)
    private AppUser follower;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "followee_id", nullable = false)
    private AppUser followee;

    @Column(nullable = false)
    private LocalDateTime createdAt;

    protected FollowRelation() {
    }

    public FollowRelation(AppUser follower, AppUser followee) {
        this.follower = follower;
        this.followee = followee;
    }

    @PrePersist
    protected void onCreate() {
        this.createdAt = LocalDateTime.now();
    }

    public Long getId() {
        return id;
    }

    public AppUser getFollower() {
        return follower;
    }

    public AppUser getFollowee() {
        return followee;
    }
}
