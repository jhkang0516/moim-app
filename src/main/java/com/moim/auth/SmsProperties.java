package com.moim.auth;

import jakarta.validation.constraints.Min;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties(prefix = "app.sms")
public class SmsProperties {

    @Min(30)
    private long codeExpirySeconds = 180;

    private boolean debugReturnCode = true;
    private String apiKey;
    private String apiSecret;
    private String fromNumber;

    public long getCodeExpirySeconds() {
        return codeExpirySeconds;
    }

    public void setCodeExpirySeconds(long codeExpirySeconds) {
        this.codeExpirySeconds = codeExpirySeconds;
    }

    public boolean isDebugReturnCode() {
        return debugReturnCode;
    }

    public void setDebugReturnCode(boolean debugReturnCode) {
        this.debugReturnCode = debugReturnCode;
    }

    public String getApiKey() {
        return apiKey;
    }

    public void setApiKey(String apiKey) {
        this.apiKey = apiKey;
    }

    public String getApiSecret() {
        return apiSecret;
    }

    public void setApiSecret(String apiSecret) {
        this.apiSecret = apiSecret;
    }

    public String getFromNumber() {
        return fromNumber;
    }

    public void setFromNumber(String fromNumber) {
        this.fromNumber = fromNumber;
    }
}
