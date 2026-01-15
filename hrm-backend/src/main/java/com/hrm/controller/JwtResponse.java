package com.hrm.controller;
import com.hrm.entity.AccessAccount;

public class JwtResponse {
    private final String jwt;
    private final AccessAccount user;

    public JwtResponse(String jwt, AccessAccount user) {
        this.jwt = jwt;
        this.user = user;
    }

    public String getJwt() { return jwt; }
    public AccessAccount getUser() { return user; }
}