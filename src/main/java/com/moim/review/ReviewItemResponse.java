package com.moim.review;

import java.time.LocalDateTime;

public record ReviewItemResponse(
        Long reviewId,
        int rating,
        String comment,
        Long reviewerUserId,
        String reviewerNickname,
        Long meetupId,
        String meetupTitle,
        LocalDateTime createdAt,
        LocalDateTime updatedAt
) {
}
