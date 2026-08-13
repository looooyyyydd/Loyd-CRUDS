package com.track2.studentcrud.auth;

public record LoginResponse(String token, String tokenType, String username) {
}
