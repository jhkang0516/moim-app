package com.moim.chat;

import java.time.LocalDateTime;

public record ChatMessageResponse(
        Long messageId,
        Long senderUserId,
        String senderNickname,
        String content,
        LocalDateTime createdAt
) {
}
