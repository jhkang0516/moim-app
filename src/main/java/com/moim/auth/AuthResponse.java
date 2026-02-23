package com.moim.auth;

public record AuthResponse(
        String accessToken,
        String tokenType,
        long expiresIn,
        UserSummary user) {
    public static AuthResponse of(String accessToken, long expiresIn, Long userId, String nickname,
            String profileImageUrl, boolean isProfileSetup, Integer age, String location, String hobbies) {
        return new AuthResponse(
                accessToken,
                "Bearer",
                expiresIn,
                new UserSummary(userId, nickname, profileImageUrl, isProfileSetup, age, location, hobbies));
    }

    public record UserSummary(Long id, String nickname, String profileImageUrl, boolean isProfileSetup, Integer age,
            String location, String hobbies) {
    }
}
