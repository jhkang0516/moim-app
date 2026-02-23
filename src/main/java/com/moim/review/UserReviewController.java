package com.moim.review;

import com.moim.config.SecurityUtils;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/users/{userId:\\d+}/reviews")
public class UserReviewController {

    private final ReviewService reviewService;

    public UserReviewController(ReviewService reviewService) {
        this.reviewService = reviewService;
    }

    @PostMapping
    public ResponseEntity<ReviewItemResponse> writeUserReview(
            @PathVariable Long userId,
            @Valid @RequestBody UserReviewWriteRequest request
    ) {
        Long reviewerId = SecurityUtils.currentUserId();
        return ResponseEntity.ok(reviewService.writeUserReview(reviewerId, userId, request));
    }

    @GetMapping
    public ResponseEntity<ReviewListResponse> listUserReviews(@PathVariable Long userId) {
        return ResponseEntity.ok(reviewService.getUserReviews(userId));
    }
}
