package com.demo.bola.controller;

import org.springframework.web.bind.annotation.*;
import com.demo.bola.util.JwtUtil;
import java.util.Map;

@RestController
@RequestMapping("/auth")
public class AuthController {

    @PostMapping("/token")
    public Map<String, String> getToken(
            @RequestBody LoginRequest request) {

        // 1. Admin Account
        if ("admin".equals(request.getUsername()) &&
                "admin123".equals(request.getPassword())) {

            String token = JwtUtil.generateToken("admin", "ROLE_ADMIN");
            return Map.of("token", token);
        }

        // 2. Attacker Account (Standard User)
        if ("user".equals(request.getUsername()) &&
                "user123".equals(request.getPassword())) {

            String token = JwtUtil.generateToken("user", "ROLE_USER");
            return Map.of("token", token);
        }

        // 3. Victim Account (Second Standard User needed for BOLA demonstration)
        if ("victim".equals(request.getUsername()) &&
                "victim123".equals(request.getPassword())) {

            String token = JwtUtil.generateToken("victim", "ROLE_USER"); // Still ROLE_USER
            return Map.of("token", token);
        }

        throw new RuntimeException("Invalid credentials");
    }
}