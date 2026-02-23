package com.moim.review;

import com.moim.config.SecurityUtils;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/meetups/{meetupId:\\d+}/reviews")
public class MeetupReviewController {

    private final ReviewService reviewService;

    public MeetupReviewController(ReviewService reviewService) {
        this.reviewService = reviewService;
    }

    @PostMapping
    public ResponseEntity<ReviewItemResponse> writeMeetupReview(
            @PathVariable Long meetupId,
            @Valid @RequestBody ReviewWriterRequest request
    ) {
        Long userId = SecurityUtils.currentUserId();
        return ResponseEntity.ok(reviewService.writeMeetupReview(userId, meetupId, request));
    }

    @GetMapping
    public ResponseEntity<ReviewListResponse> listMeetupReviews(@PathVariable Long meetupId) {
        return ResponseEntity.ok(reviewService.getMeetupReviews(meetupId));
    }
}
