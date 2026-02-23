package com.moim.social;

import com.moim.common.ApiException;
import com.moim.common.ErrorCode;
import com.moim.user.AppUser;
import com.moim.user.AppUserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
public class SocialService {

    private final AppUserRepository appUserRepository;
    private final FollowRelationRepository followRelationRepository;

    public SocialService(AppUserRepository appUserRepository, FollowRelationRepository followRelationRepository) {
        this.appUserRepository = appUserRepository;
        this.followRelationRepository = followRelationRepository;
    }

    @Transactional
    public FollowActionResponse follow(Long userId, Long targetUserId) {
        if (userId.equals(targetUserId)) {
            throw new ApiException(ErrorCode.FOLLOW_SELF_NOT_ALLOWED);
        }

        AppUser follower = appUserRepository.findById(userId)
                .orElseThrow(() -> new ApiException(ErrorCode.USER_NOT_FOUND));

        AppUser followee = appUserRepository.findById(targetUserId)
                .orElseThrow(() -> new ApiException(ErrorCode.USER_NOT_FOUND));

        if (followRelationRepository.existsByFollowerIdAndFolloweeId(userId, targetUserId)) {
            throw new ApiException(ErrorCode.ALREADY_FOLLOWING);
        }

        followRelationRepository.save(new FollowRelation(follower, followee));
        return new FollowActionResponse(userId, targetUserId, true);
    }

    @Transactional
    public FollowActionResponse unfollow(Long userId, Long targetUserId) {
        FollowRelation relation = followRelationRepository.findByFollowerIdAndFolloweeId(userId, targetUserId)
                .orElseThrow(() -> new ApiException(ErrorCode.FOLLOW_NOT_FOUND));

        followRelationRepository.delete(relation);
        return new FollowActionResponse(userId, targetUserId, false);
    }

    @Transactional(readOnly = true)
    public SocialSummaryResponse getMySocialSummary(Long userId) {
        List<FollowRelation> followingRelations = followRelationRepository.findByFollowerIdWithFollowee(userId);
        List<FollowRelation> followerRelations = followRelationRepository.findByFolloweeIdWithFollower(userId);

        List<UserSimpleResponse> following = followingRelations.stream()
                .map(fr -> toSimple(fr.getFollowee()))
                .toList();

        List<UserSimpleResponse> followers = followerRelations.stream()
                .map(fr -> toSimple(fr.getFollower()))
                .toList();

        Map<Long, UserSimpleResponse> followerMap = followers.stream()
                .collect(Collectors.toMap(UserSimpleResponse::userId, Function.identity(), (a, b) -> a));

        List<UserSimpleResponse> friends = following.stream()
                .filter(u -> followerMap.containsKey(u.userId()))
                .toList();

        return new SocialSummaryResponse(followers, following, friends);
    }

    @Transactional(readOnly = true)
    public List<UserSimpleResponse> searchUsers(Long userId, String keyword) {
        List<AppUser> users;
        if (keyword == null || keyword.isBlank()) {
            users = appUserRepository.findTop20ByIdNotOrderByIdDesc(userId);
        } else {
            users = appUserRepository.findTop20ByNicknameContainingIgnoreCaseAndIdNot(keyword.trim(), userId);
        }

        return users.stream().map(this::toSimple).toList();
    }

    private UserSimpleResponse toSimple(AppUser user) {
        return new UserSimpleResponse(user.getId(), user.getNickname());
    }
}
