package com.moim.auth;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class TokenServiceTest {

    @Mock
    private JwtProperties jwtProperties;

    @InjectMocks
    private TokenService tokenService;

    @BeforeEach
    void setUp() {
        when(jwtProperties.getSecret()).thenReturn("0123456789012345678901234567890123456789012345678901234567890123");
        when(jwtProperties.getAccessTokenExpirySeconds()).thenReturn(86400L);
        tokenService.init();
    }

    @Test
    void generateAccessToken_success() {
        String token = tokenService.generateAccessToken(1L);
        assertThat(token).isNotBlank();
    }

    @Test
    void parseUserId_success() {
        String token = tokenService.generateAccessToken(1L);
        Long userId = tokenService.parseUserId(token);
        assertThat(userId).isEqualTo(1L);
    }
}
