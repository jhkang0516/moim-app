package com.moim.user;

import com.moim.auth.AuthResponse;
import com.moim.common.ApiException;
import com.moim.common.ErrorCode;
import com.moim.config.AuthenticatedUser;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.transaction.annotation.Transactional;

@RestController
@RequestMapping("/api/v1/users")
public class UserController {

        private final AppUserRepository appUserRepository;

        public UserController(AppUserRepository appUserRepository) {
                this.appUserRepository = appUserRepository;
        }

        @Transactional(readOnly = true)
        @org.springframework.web.bind.annotation.GetMapping("/me/profile")
        public ResponseEntity<AuthResponse.UserSummary> getProfile(
                        @AuthenticationPrincipal AuthenticatedUser authUser) {
                AppUser user = appUserRepository.findById(authUser.userId())
                                .orElseThrow(() -> new ApiException(ErrorCode.RESOURCE_NOT_FOUND, "User not found"));
                return ResponseEntity.ok(new AuthResponse.UserSummary(
                                user.getId(),
                                user.getNickname(),
                                user.getProfileImageUrl(),
                                user.isProfileSetup(),
                                user.getAge(),
                                user.getLocation(),
                                user.getHobbies()));
        }

        @Transactional
        @PutMapping("/me/profile")
        public ResponseEntity<AuthResponse.UserSummary> updateProfile(
                        @AuthenticationPrincipal AuthenticatedUser authUser,
                        @Valid @RequestBody ProfileUpdateRequest request) {
                AppUser user = appUserRepository.findById(authUser.userId())
                                .orElseThrow(() -> new ApiException(ErrorCode.RESOURCE_NOT_FOUND, "User not found"));

                user.updateProfile(
                                request.nickname(),
                                request.age(),
                                request.location(),
                                request.hobbies(),
                                request.profileImageUrl());

                appUserRepository.save(user);

                return ResponseEntity.ok(new AuthResponse.UserSummary(
                                user.getId(),
                                user.getNickname(),
                                user.getProfileImageUrl(),
                                user.isProfileSetup(),
                                user.getAge(),
                                user.getLocation(),
                                user.getHobbies()));
        }
}
