package com.moim.social;

import com.moim.user.AppUserRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class SocialServiceTest {

    @Mock
    private AppUserRepository appUserRepository;
    @Mock
    private FollowRelationRepository followRelationRepository;

    @InjectMocks
    private SocialService socialService;

    @Test
    void follow() {
    }

    @Test
    void unfollow() {
    }

    @Test
    void getMySocialSummary() {
    }

    @Test
    void searchUsers() {
    }
}
