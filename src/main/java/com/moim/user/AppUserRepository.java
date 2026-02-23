package com.moim.user;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface AppUserRepository extends JpaRepository<AppUser, Long> {

    Optional<AppUser> findByAuthProviderAndProviderUserId(AuthProvider provider, String providerUserId);

    Optional<AppUser> findByPhoneNumber(String phoneNumber);

    List<AppUser> findTop20ByIdNotOrderByIdDesc(Long userId);

    List<AppUser> findTop20ByNicknameContainingIgnoreCaseAndIdNot(String keyword, Long userId);
}
