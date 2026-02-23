package com.moim.social;

import java.util.List;

public record SocialSummaryResponse(
        List<UserSimpleResponse> followers,
        List<UserSimpleResponse> following,
        List<UserSimpleResponse> friends
) {
}
