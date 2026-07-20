package com.hydrowatch.dto;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;

/** Water test values submitted by a field worker or laboratory. */
public record WaterDTO(
        Long id,
        @NotNull Long villageId,
        String villageName,
        LocalDate sampleDate,
        @DecimalMin("0.0") @DecimalMax("14.0") Double ph,
        @DecimalMin("0.0") Double turbidity,
        @DecimalMin("0.0") Double tds,
        @DecimalMin("0.0") Double chlorine,
        @DecimalMin("0.0") Double ecoli,
        Boolean safe,
        @Size(max = 1000) String notes
) {
}
