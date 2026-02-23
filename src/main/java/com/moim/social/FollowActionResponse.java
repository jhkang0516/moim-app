package com.moim.social;

public record FollowActionResponse(
        Long followerUserId,
        Long followeeUserId,
        boolean following
) {
}
