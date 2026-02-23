package com.moim.user;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Size;

public record ProfileUpdateRequest(
        @Size(max = 50) String nickname,

        @Min(1) @Max(150) Integer age,

        @Size(max = 100) String location,

        @Size(max = 200) String hobbies,

        @Size(max = 500) String profileImageUrl) {
}
