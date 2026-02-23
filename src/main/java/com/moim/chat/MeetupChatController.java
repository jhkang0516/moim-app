package com.moim.chat;

import com.moim.config.SecurityUtils;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

@RestController
@Validated
@RequestMapping("/api/v1/meetups/{meetupId:\\d+}/chat")
public class MeetupChatController {

    private final MeetupChatService meetupChatService;

    public MeetupChatController(MeetupChatService meetupChatService) {
        this.meetupChatService = meetupChatService;
    }

    @PostMapping
    public ResponseEntity<ChatMessageResponse> sendMessage(
            @PathVariable Long meetupId,
            @Valid @RequestBody SendChatMessageRequest request
    ) {
        Long userId = SecurityUtils.currentUserId();
        return ResponseEntity.ok(meetupChatService.sendMessage(userId, meetupId, request));
    }

    @GetMapping
    public ResponseEntity<ChatMessagesResponse> listMessages(
            @PathVariable Long meetupId,
            @RequestParam(required = false) Long cursorId,
            @RequestParam(defaultValue = "30") @Min(1) @Max(100) Integer size
    ) {
        Long userId = SecurityUtils.currentUserId();
        return ResponseEntity.ok(meetupChatService.listMessages(userId, meetupId, cursorId, size));
    }
}
