package com.moim.chat;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record SendChatMessageRequest(
        @NotBlank(message = "content is required")
        @Size(max = 500, message = "content must be <= 500 chars")
        String content
) {
}
