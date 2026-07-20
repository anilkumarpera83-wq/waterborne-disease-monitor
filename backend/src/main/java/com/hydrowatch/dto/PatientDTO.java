package com.hydrowatch.dto;

import com.hydrowatch.entity.Disease;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.LocalDateTime;

/** Transport representation of a reported patient case. */
public record PatientDTO(
        Long id,
        @NotBlank @Size(max = 120) String fullName,
        @NotNull @Min(0) @Max(130) Integer age,
        @NotBlank @Size(max = 30) String gender,
        @Size(max = 25) String phone,
        @NotNull Disease disease,
        @NotNull Long villageId,
        String villageName,
        @Size(max = 150) String hospitalName,
        LocalDateTime reportedAt
) {
}
