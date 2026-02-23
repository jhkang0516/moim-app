package com.moim.auth;

import com.fasterxml.jackson.databind.JsonNode;
import com.moim.common.ApiException;
import com.moim.common.ErrorCode;
import org.springframework.http.HttpHeaders;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

@Component
public class KakaoOAuthClient {

    private final RestClient restClient;

    public KakaoOAuthClient(RestClient.Builder restClientBuilder) {
        this.restClient = restClientBuilder.baseUrl("https://kapi.kakao.com").build();
    }

    public KakaoProfile getProfile(String accessToken) {
        try {
            JsonNode response = restClient.get()
                    .uri("/v2/user/me")
                    .header(HttpHeaders.AUTHORIZATION, "Bearer " + accessToken)
                    .retrieve()
                    .body(JsonNode.class);

            if (response == null || response.path("id").isMissingNode()) {
                throw new ApiException(ErrorCode.INVALID_KAKAO_TOKEN);
            }

            String kakaoId = response.path("id").asText();
            String nickname = response.path("kakao_account").path("profile").path("nickname").asText("kakao-" + kakaoId);
            return new KakaoProfile(kakaoId, nickname);
        } catch (RestClientException e) {
            throw new ApiException(ErrorCode.INVALID_KAKAO_TOKEN);
        }
    }
}
