package com.moim.user;

import jakarta.persistence.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "app_users", uniqueConstraints = {
        @UniqueConstraint(name = "uk_provider_user", columnNames = { "auth_provider", "provider_user_id" }),
        @UniqueConstraint(name = "uk_phone_number", columnNames = { "phone_number" })
})
public class AppUser {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Enumerated(EnumType.STRING)
    @Column(name = "auth_provider", nullable = false, length = 20)
    private AuthProvider authProvider;

    @Column(name = "provider_user_id", length = 100)
    private String providerUserId;

    @Column(name = "phone_number", length = 20)
    private String phoneNumber;

    @Column(nullable = false, length = 50)
    private String nickname;

    @Column
    private Integer age;

    @Column(length = 100)
    private String location;

    @Column(length = 200)
    private String hobbies;

    @Column(name = "profile_image_url", length = 500)
    private String profileImageUrl;

    @Column(name = "is_profile_setup", nullable = false)
    private boolean isProfileSetup = false;

    @Column(nullable = false)
    private LocalDateTime createdAt;

    @Column(nullable = false)
    private LocalDateTime updatedAt;

    protected AppUser() {
    }

    public AppUser(AuthProvider authProvider, String providerUserId, String phoneNumber, String nickname) {
        this.authProvider = authProvider;
        this.providerUserId = providerUserId;
        this.phoneNumber = phoneNumber;
        this.nickname = nickname;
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

    public AuthProvider getAuthProvider() {
        return authProvider;
    }

    public String getProviderUserId() {
        return providerUserId;
    }

    public String getPhoneNumber() {
        return phoneNumber;
    }

    public String getNickname() {
        return nickname;
    }

    public Integer getAge() {
        return age;
    }

    public String getLocation() {
        return location;
    }

    public String getHobbies() {
        return hobbies;
    }

    public String getProfileImageUrl() {
        return profileImageUrl;
    }

    public boolean isProfileSetup() {
        return isProfileSetup;
    }

    public void updateProfile(String nickname, Integer age, String location, String hobbies, String profileImageUrl) {
        if (nickname != null && !nickname.isBlank()) {
            this.nickname = nickname;
        }
        this.age = age;
        this.location = location;
        this.hobbies = hobbies;
        if (profileImageUrl != null && !profileImageUrl.isBlank()) {
            this.profileImageUrl = profileImageUrl;
        }
        this.isProfileSetup = true;
    }

    public void changeNickname(String nickname) {
        this.nickname = nickname;
    }
}
