package com.hydrowatch.exception;

/** Raised when a requested HydroWatch record does not exist. */
public class ResourceNotFoundException extends RuntimeException {
    public ResourceNotFoundException(String resource, Object id) {
        super(resource + " with id " + id + " was not found.");
    }

    public ResourceNotFoundException(String message) {
        super(message);
    }
}
