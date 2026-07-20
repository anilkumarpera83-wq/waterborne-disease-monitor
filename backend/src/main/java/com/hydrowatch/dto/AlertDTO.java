package com.hydrowatch.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.time.LocalDateTime;

/** A public-health notification associated with a village. */
public record AlertDTO(
        Long id,
        @NotBlank @Size(max = 150) String title,
        @NotBlank @Size(max = 2000) String message,
        @NotBlank @Size(max = 30) String severity,
        String status,
        Long villageId,
        String villageName,
        LocalDateTime createdAt
) {
}
