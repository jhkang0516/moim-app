package com.moim.auth;

import com.moim.user.AppUserRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class AuthServiceTest {

    @Mock
    private KakaoOAuthClient kakaoOAuthClient;
    @Mock
    private AppUserRepository appUserRepository;
    @Mock
    private SmsVerificationRepository smsVerificationRepository;
    @Mock
    private SmsProperties smsProperties;
    @Mock
    private TokenService tokenService;

    @InjectMocks
    private AuthService authService;

    @Test
    void loginWithKakao() {
    }

    @Test
    void requestSmsCode() {
    }

    @Test
    void verifySmsCode() {
    }
}
