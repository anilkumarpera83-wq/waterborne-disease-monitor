package com.hydrowatch.dto;

/** A compact village representation suitable for dashboard selections. */
public record VillageDTO(
        Long id,
        String name,
        String mandal,
        String district,
        Long population,
        Double latitude,
        Double longitude
) {
}
