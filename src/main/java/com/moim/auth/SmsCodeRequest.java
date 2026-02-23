package com.moim.auth;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;

public record SmsCodeRequest(
        @NotBlank(message = "phoneNumber is required")
        @Pattern(regexp = "^[+0-9\\- ]{10,20}$", message = "phoneNumber format is invalid")
        String phoneNumber
) {
}
