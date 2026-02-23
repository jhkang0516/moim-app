package com.moim.chat;

import java.util.List;

public record ChatMessagesResponse(
        List<ChatMessageResponse> messages,
        Long nextCursorId,
        boolean hasMore
) {
}
