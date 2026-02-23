package com.moim.chat;

import com.moim.meetup.MeetupParticipantRepository;
import com.moim.meetup.MeetupRepository;
import com.moim.user.AppUserRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class MeetupChatServiceTest {

    @Mock
    private MeetupRepository meetupRepository;
    @Mock
    private MeetupParticipantRepository meetupParticipantRepository;
    @Mock
    private AppUserRepository appUserRepository;
    @Mock
    private MeetupChatMessageRepository meetupChatMessageRepository;

    @InjectMocks
    private MeetupChatService meetupChatService;

    @Test
    void sendMessage() {
    }

    @Test
    void listMessages() {
    }
}
