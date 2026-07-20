package com.hydrowatch.dto;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Min;
import java.time.LocalDateTime;

/** Model output or an operator-entered disease-risk prediction. */
public record PredictionDTO(
        Long id,
        Long villageId,
        String villageName,
        LocalDateTime predictedAt,
        @DecimalMin("0.0") @DecimalMax("1.0") Double riskScore,
        String riskLevel,
        @Min(0) Integer casesForecast,
        String recommendations
) {
}
