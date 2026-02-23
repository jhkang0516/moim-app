package com.moim.social;

import com.moim.config.SecurityUtils;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/social")
public class SocialController {

    private final SocialService socialService;

    public SocialController(SocialService socialService) {
        this.socialService = socialService;
    }

    @PostMapping("/follows/{targetUserId}")
    public ResponseEntity<FollowActionResponse> follow(@PathVariable Long targetUserId) {
        Long userId = SecurityUtils.currentUserId();
        return ResponseEntity.ok(socialService.follow(userId, targetUserId));
    }

    @DeleteMapping("/follows/{targetUserId}")
    public ResponseEntity<FollowActionResponse> unfollow(@PathVariable Long targetUserId) {
        Long userId = SecurityUtils.currentUserId();
        return ResponseEntity.ok(socialService.unfollow(userId, targetUserId));
    }

    @GetMapping("/me")
    public ResponseEntity<SocialSummaryResponse> mySocialSummary() {
        Long userId = SecurityUtils.currentUserId();
        return ResponseEntity.ok(socialService.getMySocialSummary(userId));
    }

    @GetMapping("/users")
    public ResponseEntity<List<UserSimpleResponse>> searchUsers(@RequestParam(required = false) String keyword) {
        Long userId = SecurityUtils.currentUserId();
        return ResponseEntity.ok(socialService.searchUsers(userId, keyword));
    }
}
