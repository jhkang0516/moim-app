package com.moim.meetup;

import com.moim.user.AppUser;
import jakarta.persistence.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "meetups")
public class Meetup {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 100)
    private String title;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    private ActivityCategory activityCategory;

    @Column(nullable = false, length = 120)
    private String locationName;

    private Double latitude;

    private Double longitude;

    @Column(nullable = false)
    private LocalDateTime startAt;

    private Integer maxParticipants;

    @Column(length = 500)
    private String description;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private MeetupStatus status;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "host_user_id", nullable = false)
    private AppUser host;

    @Column(nullable = false)
    private LocalDateTime createdAt;

    @Column(nullable = false)
    private LocalDateTime updatedAt;

    protected Meetup() {
    }

    public Meetup(
            String title,
            ActivityCategory activityCategory,
            String locationName,
            Double latitude,
            Double longitude,
            LocalDateTime startAt,
            Integer maxParticipants,
            String description,
            AppUser host
    ) {
        this.title = title;
        this.activityCategory = activityCategory;
        this.locationName = locationName;
        this.latitude = latitude;
        this.longitude = longitude;
        this.startAt = startAt;
        this.maxParticipants = maxParticipants;
        this.description = description;
        this.host = host;
        this.status = MeetupStatus.OPEN;
    }

    @PrePersist
    protected void onCreate() {
        this.createdAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        this.updatedAt = LocalDateTime.now();
    }

    public Long getId() {
        return id;
    }

    public String getTitle() {
        return title;
    }

    public ActivityCategory getActivityCategory() {
        return activityCategory;
    }

    public String getLocationName() {
        return locationName;
    }

    public Double getLatitude() {
        return latitude;
    }

    public Double getLongitude() {
        return longitude;
    }

    public LocalDateTime getStartAt() {
        return startAt;
    }

    public Integer getMaxParticipants() {
        return maxParticipants;
    }

    public String getDescription() {
        return description;
    }

    public MeetupStatus getStatus() {
        return status;
    }

    public AppUser getHost() {
        return host;
    }

    public void markFull() {
        this.status = MeetupStatus.FULL;
    }

    public void markOpen() {
        this.status = MeetupStatus.OPEN;
    }

    public void markClosed() {
        this.status = MeetupStatus.CLOSED;
    }
}
