package com.moim.meetup;

import jakarta.validation.constraints.*;

import java.time.LocalDateTime;

public record CreateMeetupRequest(
        @NotBlank(message = "title is required")
        @Size(max = 100, message = "title must be <= 100 chars")
        String title,

        @NotNull(message = "activityCategory is required")
        ActivityCategory activityCategory,

        @NotBlank(message = "locationName is required")
        @Size(max = 120, message = "locationName must be <= 120 chars")
        String locationName,

        @DecimalMin(value = "-90.0", message = "latitude must be >= -90")
        @DecimalMax(value = "90.0", message = "latitude must be <= 90")
        Double latitude,

        @DecimalMin(value = "-180.0", message = "longitude must be >= -180")
        @DecimalMax(value = "180.0", message = "longitude must be <= 180")
        Double longitude,

        @NotNull(message = "startAt is required")
        LocalDateTime startAt,

        @Min(value = 2, message = "maxParticipants must be >= 2")
        @Max(value = 100, message = "maxParticipants must be <= 100")
        Integer maxParticipants,

        @Size(max = 500, message = "description must be <= 500 chars")
        String description
) {
}
