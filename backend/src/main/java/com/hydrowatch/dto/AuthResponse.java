package com.hydrowatch.dto;

/** Token and safe user information returned after authentication. */
public record AuthResponse(
        String token,
        Long userId,
        String name,
        String email,
        String role
) {
}
