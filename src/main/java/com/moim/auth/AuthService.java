package com.moim.auth;

import com.moim.common.ApiException;
import com.moim.common.ErrorCode;
import com.moim.user.AppUser;
import com.moim.user.AppUserRepository;
import com.moim.user.AuthProvider;
import net.nurigo.sdk.NurigoApp;
import net.nurigo.sdk.message.model.Message;
import net.nurigo.sdk.message.request.SingleMessageSendingRequest;
import net.nurigo.sdk.message.service.DefaultMessageService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.security.SecureRandom;
import java.time.LocalDateTime;

@Service
public class AuthService {

    private static final SecureRandom RANDOM = new SecureRandom();

    private final KakaoOAuthClient kakaoOAuthClient;
    private final AppUserRepository appUserRepository;
    private final SmsVerificationRepository smsVerificationRepository;
    private final SmsProperties smsProperties;
    private final TokenService tokenService;
    private DefaultMessageService messageService;

    public AuthService(
            KakaoOAuthClient kakaoOAuthClient,
            AppUserRepository appUserRepository,
            SmsVerificationRepository smsVerificationRepository,
            SmsProperties smsProperties,
            TokenService tokenService) {
        this.kakaoOAuthClient = kakaoOAuthClient;
        this.appUserRepository = appUserRepository;
        this.smsVerificationRepository = smsVerificationRepository;
        this.smsProperties = smsProperties;
        this.tokenService = tokenService;

        // Initialize CoolSMS SDK only if API key is provided
        if (smsProperties.getApiKey() != null && !smsProperties.getApiKey().isBlank()) {
            this.messageService = NurigoApp.INSTANCE.initialize(
                    smsProperties.getApiKey(),
                    smsProperties.getApiSecret(),
                    "https://api.coolsms.co.kr");
        }
    }

    @Transactional
    public AuthResponse loginWithKakao(KakaoLoginRequest request) {
        KakaoProfile profile = kakaoOAuthClient.getProfile(request.accessToken());

        AppUser user = appUserRepository.findByAuthProviderAndProviderUserId(AuthProvider.KAKAO, profile.kakaoId())
                .map(existing -> {
                    if (profile.nickname() != null && !profile.nickname().isBlank()) {
                        existing.changeNickname(profile.nickname());
                    }
                    return existing;
                })
                .orElseGet(() -> appUserRepository.save(
                        new AppUser(AuthProvider.KAKAO, profile.kakaoId(), null, defaultKakaoNickname(profile))));

        return issueToken(user);
    }

    @Transactional
    public SmsCodeRequestResponse requestSmsCode(SmsCodeRequest request) {
        String phoneNumber = normalizePhoneNumber(request.phoneNumber());
        String code = randomSixDigits();
        LocalDateTime expiresAt = LocalDateTime.now().plusSeconds(smsProperties.getCodeExpirySeconds());

        SmsVerification verification = smsVerificationRepository
                .save(new SmsVerification(phoneNumber, code, expiresAt));

        // Send SMS via CoolSMS if configured, and not debugging
        if (!smsProperties.isDebugReturnCode() && this.messageService != null) {
            Message message = new Message();
            message.setFrom(smsProperties.getFromNumber());
            message.setTo(phoneNumber);
            message.setText("[모임만들기] 인증번호는 [" + code + "] 입니다.");

            try {
                this.messageService.sendOne(new SingleMessageSendingRequest(message));
            } catch (Exception e) {
                // Log and swallow exception, or throw custom API exception
                System.err.println("Failed to send SMS: " + e.getMessage());
                throw new ApiException(ErrorCode.INVALID_INPUT, "Failed to send SMS text: " + e.getMessage());
            }
        }

        return new SmsCodeRequestResponse(
                verification.getId(),
                verification.getExpiresAt(),
                smsProperties.isDebugReturnCode() ? code : null);
    }

    @Transactional
    public AuthResponse verifySmsCode(SmsCodeVerifyRequest request) {
        String phoneNumber = normalizePhoneNumber(request.phoneNumber());

        SmsVerification verification = smsVerificationRepository.findTopByPhoneNumberOrderByCreatedAtDesc(phoneNumber)
                .orElseThrow(() -> new ApiException(ErrorCode.SMS_CODE_NOT_FOUND));

        if (LocalDateTime.now().isAfter(verification.getExpiresAt())) {
            throw new ApiException(ErrorCode.SMS_CODE_EXPIRED);
        }

        if (!verification.getCode().equals(request.code())) {
            throw new ApiException(ErrorCode.SMS_CODE_INVALID);
        }

        verification.markVerified();

        AppUser user = appUserRepository.findByPhoneNumber(phoneNumber)
                .orElseGet(() -> appUserRepository.save(
                        new AppUser(AuthProvider.PHONE, phoneNumber, phoneNumber, defaultPhoneNickname(phoneNumber))));

        return issueToken(user);
    }

    private AuthResponse issueToken(AppUser user) {
        String accessToken = tokenService.generateAccessToken(user.getId());
        return AuthResponse.of(
                accessToken,
                tokenService.accessTokenExpirySeconds(),
                user.getId(),
                user.getNickname(),
                user.getProfileImageUrl(),
                user.isProfileSetup(),
                user.getAge(),
                user.getLocation(),
                user.getHobbies());
    }

    private String normalizePhoneNumber(String raw) {
        String normalized = raw.replaceAll("[^0-9+]", "");

        long plusCount = normalized.chars().filter(c -> c == '+').count();
        if (plusCount > 1 || (plusCount == 1 && !normalized.startsWith("+"))) {
            throw new ApiException(ErrorCode.INVALID_INPUT, "phoneNumber format is invalid");
        }

        String digits = normalized.startsWith("+") ? normalized.substring(1) : normalized;
        if (digits.length() < 10 || digits.length() > 15) {
            throw new ApiException(ErrorCode.INVALID_INPUT, "phoneNumber format is invalid");
        }

        return normalized;
    }

    private String defaultKakaoNickname(KakaoProfile profile) {
        if (profile.nickname() != null && !profile.nickname().isBlank()) {
            return profile.nickname();
        }
        return "kakao-" + profile.kakaoId();
    }

    private String defaultPhoneNickname(String phoneNumber) {
        String suffix = phoneNumber.length() >= 4 ? phoneNumber.substring(phoneNumber.length() - 4) : phoneNumber;
        return "user-" + suffix;
    }

    private String randomSixDigits() {
        int value = 100000 + RANDOM.nextInt(900000);
        return String.valueOf(value);
    }
}
