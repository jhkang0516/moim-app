package com.moim.auth;

import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/auth")
public class AuthController {

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/kakao")
    public ResponseEntity<AuthResponse> kakaoLogin(@Valid @RequestBody KakaoLoginRequest request) {
        return ResponseEntity.ok(authService.loginWithKakao(request));
    }

    @PostMapping("/sms/request")
    public ResponseEntity<SmsCodeRequestResponse> requestSmsCode(@Valid @RequestBody SmsCodeRequest request) {
        return ResponseEntity.ok(authService.requestSmsCode(request));
    }

    @PostMapping("/sms/verify")
    public ResponseEntity<AuthResponse> verifySmsCode(@Valid @RequestBody SmsCodeVerifyRequest request) {
        return ResponseEntity.ok(authService.verifySmsCode(request));
    }
}
