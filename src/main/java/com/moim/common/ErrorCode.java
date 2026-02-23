package com.moim.common;

import org.springframework.http.HttpStatus;

public enum ErrorCode {
    UNAUTHORIZED(HttpStatus.UNAUTHORIZED, "AUTH_001", "Unauthorized"),
    FORBIDDEN(HttpStatus.FORBIDDEN, "AUTH_002", "Forbidden"),
    INVALID_INPUT(HttpStatus.BAD_REQUEST, "COMMON_001", "Invalid input"),
    RESOURCE_NOT_FOUND(HttpStatus.NOT_FOUND, "COMMON_002", "Resource not found"),
    INTERNAL_SERVER_ERROR(HttpStatus.INTERNAL_SERVER_ERROR, "COMMON_500", "Internal server error"),

    INVALID_KAKAO_TOKEN(HttpStatus.UNAUTHORIZED, "AUTH_101", "Invalid kakao access token"),
    SMS_CODE_NOT_FOUND(HttpStatus.BAD_REQUEST, "AUTH_102", "SMS code request not found"),
    SMS_CODE_EXPIRED(HttpStatus.BAD_REQUEST, "AUTH_103", "SMS code has expired"),
    SMS_CODE_INVALID(HttpStatus.BAD_REQUEST, "AUTH_104", "Invalid SMS code"),

    USER_NOT_FOUND(HttpStatus.NOT_FOUND, "USER_001", "User not found"),
    FOLLOW_SELF_NOT_ALLOWED(HttpStatus.BAD_REQUEST, "USER_101", "Cannot follow yourself"),
    ALREADY_FOLLOWING(HttpStatus.CONFLICT, "USER_102", "Already following user"),
    FOLLOW_NOT_FOUND(HttpStatus.NOT_FOUND, "USER_103", "Follow relation not found"),

    MEETUP_NOT_FOUND(HttpStatus.NOT_FOUND, "MEETUP_001", "Meetup not found"),
    MEETUP_FULL(HttpStatus.CONFLICT, "MEETUP_002", "Meetup is full"),
    ALREADY_JOINED(HttpStatus.CONFLICT, "MEETUP_003", "Already joined meetup"),
    CANNOT_LEAVE_HOST(HttpStatus.BAD_REQUEST, "MEETUP_004", "Host cannot leave own meetup"),
    MEETUP_CLOSED(HttpStatus.CONFLICT, "MEETUP_005", "Meetup is closed"),
    MEETUP_ALREADY_STARTED(HttpStatus.CONFLICT, "MEETUP_006", "Meetup already started"),
    MEETUP_NOT_PARTICIPANT(HttpStatus.BAD_REQUEST, "MEETUP_007", "User is not a participant"),

    REVIEW_NOT_ALLOWED_YET(HttpStatus.CONFLICT, "REVIEW_001", "Review is allowed after meetup starts"),
    REVIEW_SELF_NOT_ALLOWED(HttpStatus.BAD_REQUEST, "REVIEW_002", "Cannot review yourself"),
    REVIEW_TARGET_NOT_PARTICIPANT(HttpStatus.BAD_REQUEST, "REVIEW_003", "Target user is not a meetup participant");

    private final HttpStatus status;
    private final String code;
    private final String message;

    ErrorCode(HttpStatus status, String code, String message) {
        this.status = status;
        this.code = code;
        this.message = message;
    }

    public HttpStatus getStatus() {
        return status;
    }

    public String getCode() {
        return code;
    }

    public String getMessage() {
        return message;
    }
}
