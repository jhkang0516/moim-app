package com.moim.auth;

import jakarta.validation.constraints.NotBlank;

public record KakaoLoginRequest(
        @NotBlank(message = "accessToken is required")
        String accessToken
) {
}
