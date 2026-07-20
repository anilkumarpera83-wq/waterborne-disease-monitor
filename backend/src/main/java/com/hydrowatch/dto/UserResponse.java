package com.hydrowatch.dto;

/** A user representation that deliberately excludes the password hash. */
public record UserResponse(Long id, String name, String email, String role, boolean active) {
}
