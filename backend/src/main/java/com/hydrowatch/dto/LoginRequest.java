package com.hydrowatch.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

/** Credentials accepted by the sign-in endpoint. */
public record LoginRequest(
        @NotBlank @Email String email,
        @NotBlank String password
) {
}
