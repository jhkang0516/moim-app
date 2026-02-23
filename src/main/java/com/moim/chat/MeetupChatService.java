package com.moim.chat;

import com.moim.common.ApiException;
import com.moim.common.ErrorCode;
import com.moim.meetup.Meetup;
import com.moim.meetup.MeetupParticipantRepository;
import com.moim.meetup.MeetupRepository;
import com.moim.user.AppUser;
import com.moim.user.AppUserRepository;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

@Service
public class MeetupChatService {

    private static final int MAX_PAGE_SIZE = 100;

    private final MeetupRepository meetupRepository;
    private final MeetupParticipantRepository meetupParticipantRepository;
    private final AppUserRepository appUserRepository;
    private final MeetupChatMessageRepository meetupChatMessageRepository;

    public MeetupChatService(
            MeetupRepository meetupRepository,
            MeetupParticipantRepository meetupParticipantRepository,
            AppUserRepository appUserRepository,
            MeetupChatMessageRepository meetupChatMessageRepository
    ) {
        this.meetupRepository = meetupRepository;
        this.meetupParticipantRepository = meetupParticipantRepository;
        this.appUserRepository = appUserRepository;
        this.meetupChatMessageRepository = meetupChatMessageRepository;
    }

    @Transactional
    public ChatMessageResponse sendMessage(Long userId, Long meetupId, SendChatMessageRequest request) {
        Meetup meetup = meetupRepository.findById(meetupId)
                .orElseThrow(() -> new ApiException(ErrorCode.MEETUP_NOT_FOUND));

        ensureParticipant(userId, meetupId);

        AppUser sender = appUserRepository.findById(userId)
                .orElseThrow(() -> new ApiException(ErrorCode.USER_NOT_FOUND));

        MeetupChatMessage message = meetupChatMessageRepository.save(new MeetupChatMessage(meetup, sender, request.content().trim()));
        return toResponse(message);
    }

    @Transactional(readOnly = true)
    public ChatMessagesResponse listMessages(Long userId, Long meetupId, Long cursorId, Integer size) {
        meetupRepository.findById(meetupId)
                .orElseThrow(() -> new ApiException(ErrorCode.MEETUP_NOT_FOUND));

        ensureParticipant(userId, meetupId);

        int pageSize = Math.min(size == null ? 30 : size, MAX_PAGE_SIZE);
        List<MeetupChatMessage> fetched = meetupChatMessageRepository.findPageByMeetupId(
                meetupId,
                cursorId,
                PageRequest.of(0, pageSize + 1)
        );

        boolean hasMore = fetched.size() > pageSize;
        List<MeetupChatMessage> pageItems = hasMore ? fetched.subList(0, pageSize) : fetched;

        List<ChatMessageResponse> messages = new ArrayList<>(pageItems.stream().map(this::toResponse).toList());
        Collections.reverse(messages);

        Long nextCursorId = hasMore ? pageItems.get(pageItems.size() - 1).getId() : null;

        return new ChatMessagesResponse(messages, nextCursorId, hasMore);
    }

    private void ensureParticipant(Long userId, Long meetupId) {
        if (!meetupParticipantRepository.existsByMeetupIdAndUserId(meetupId, userId)) {
            throw new ApiException(ErrorCode.MEETUP_NOT_PARTICIPANT);
        }
    }

    private ChatMessageResponse toResponse(MeetupChatMessage message) {
        return new ChatMessageResponse(
                message.getId(),
                message.getSender().getId(),
                message.getSender().getNickname(),
                message.getContent(),
                message.getCreatedAt()
        );
    }
}
