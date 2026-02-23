package com.moim.auth;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;

public record SmsCodeVerifyRequest(
        @NotBlank(message = "phoneNumber is required")
        @Pattern(regexp = "^[+0-9\\- ]{10,20}$", message = "phoneNumber format is invalid")
        String phoneNumber,

        @NotBlank(message = "code is required")
        @Pattern(regexp = "^[0-9]{6}$", message = "code must be 6 digits")
        String code
) {
}
