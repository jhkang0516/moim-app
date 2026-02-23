package com.moim.review;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record UserReviewWriteRequest(
        @NotNull(message = "meetupId is required")
        Long meetupId,

        @Min(value = 1, message = "rating must be >= 1")
        @Max(value = 5, message = "rating must be <= 5")
        int rating,

        @Size(max = 500, message = "comment must be <= 500 chars")
        String comment
) {
}
