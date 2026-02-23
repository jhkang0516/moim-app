package com.moim.review;

import java.util.List;

public record ReviewListResponse(
        double averageRating,
        long reviewCount,
        List<ReviewItemResponse> reviews
) {
}
