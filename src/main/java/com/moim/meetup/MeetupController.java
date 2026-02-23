package com.moim.meetup;

import com.moim.config.SecurityUtils;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Min;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@Validated
@RequestMapping("/api/v1/meetups")
public class MeetupController {

    private final MeetupService meetupService;

    public MeetupController(MeetupService meetupService) {
        this.meetupService = meetupService;
    }

    @GetMapping
    public ResponseEntity<List<MeetupSummaryResponse>> listMeetups(
            @RequestParam(defaultValue = "NOW") HomeTimeFilter time,
            @RequestParam(required = false) ActivityCategory category,
            @RequestParam(required = false) Double userLat,
            @RequestParam(required = false) Double userLng,
            @RequestParam(required = false) @Min(value = 1, message = "distanceKm must be >= 1") Double distanceKm
    ) {
        return ResponseEntity.ok(meetupService.listHomeMeetups(time, category, userLat, userLng, distanceKm));
    }

    @PostMapping
    public ResponseEntity<MeetupDetailResponse> createMeetup(@Valid @RequestBody CreateMeetupRequest request) {
        Long userId = SecurityUtils.currentUserId();
        return ResponseEntity.ok(meetupService.createMeetup(userId, request));
    }

    @GetMapping("/{meetupId:\\d+}")
    public ResponseEntity<MeetupDetailResponse> getMeetup(@PathVariable Long meetupId) {
        Long userId = SecurityUtils.currentUserId();
        return ResponseEntity.ok(meetupService.getMeetupDetail(userId, meetupId));
    }

    @PostMapping("/{meetupId:\\d+}/join")
    public ResponseEntity<MeetupActionResponse> joinMeetup(@PathVariable Long meetupId) {
        Long userId = SecurityUtils.currentUserId();
        return ResponseEntity.ok(meetupService.joinMeetup(userId, meetupId));
    }

    @DeleteMapping("/{meetupId:\\d+}/join")
    public ResponseEntity<MeetupActionResponse> leaveMeetup(@PathVariable Long meetupId) {
        Long userId = SecurityUtils.currentUserId();
        return ResponseEntity.ok(meetupService.leaveMeetup(userId, meetupId));
    }

    @GetMapping("/me")
    public ResponseEntity<MyMeetupsResponse> myMeetups() {
        Long userId = SecurityUtils.currentUserId();
        return ResponseEntity.ok(meetupService.getMyMeetups(userId));
    }
}
