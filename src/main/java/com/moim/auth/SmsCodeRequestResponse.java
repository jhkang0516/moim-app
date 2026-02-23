package com.moim.auth;

import java.time.LocalDateTime;

public record SmsCodeRequestResponse(
        Long requestId,
        LocalDateTime expiresAt,
        String debugCode
) {
}
