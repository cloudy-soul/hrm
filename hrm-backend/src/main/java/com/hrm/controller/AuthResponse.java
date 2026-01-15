package com.hrm.controller;
import com.hrm.entity.AccessAccount;

public class AuthResponse {
    private String message;
    private AccessAccount user;

    public AuthResponse(String message, AccessAccount user) {
        this.message = message;
        this.user = user;
    }

    public String getMessage() { return message; }
    public AccessAccount getUser() { return user; }
}