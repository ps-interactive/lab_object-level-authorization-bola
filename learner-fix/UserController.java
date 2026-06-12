package com.demo.bola.controller;

import com.demo.bola.model.User;
import com.demo.bola.repository.UserRepository;
import org.springframework.web.bind.annotation.*;
import org.springframework.security.core.context.SecurityContextHolder;

@RestController
@RequestMapping("/api/users")
public class UserController {

    private final UserRepository userRepository;

    public UserController(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    /**
     * Helper method to extract the authenticated user's entity from the database.
     * Looks up the user using the username stored in the Spring Security context.
     */
    private User getAuthenticatedUser() {
        var authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || !authentication.isAuthenticated()) {
            throw new RuntimeException("Unauthorized: No active security context");
        }
        
        // The principal here is the username String injected by JwtAuthenticationFilter
        String currentUsername = (String) authentication.getPrincipal();
        
        // Lookup the user in your database by username
        User user = userRepository.findByUsername(currentUsername);
        if (user == null) {
            throw new RuntimeException("Unauthorized: Authenticated user record not found");
        }
        return user;
    }

    // =====================================================
    // MITIGATED ENDPOINT (READ)
    // =====================================================
    @GetMapping("/{id}")
    public User getUser(@PathVariable("id") Long id) {
        User currentUser = getAuthenticatedUser();
        
        // BOLA FIX: Verify resource ownership before serving data
        if (!id.equals(currentUser.getId())) {
            throw new RuntimeException("Access Denied: You do not have permission to view this profile.");
        }

        return userRepository.findById(id);
    }

    // =====================================================
    // MITIGATED ENDPOINT (WRITE)
    // =====================================================
    @PutMapping("/{id}")
    public User updateUser(
            @PathVariable("id") Long id,
            @RequestBody User userUpdate
    ) {
        User currentUser = getAuthenticatedUser();

        // BOLA FIX: Verify resource ownership before mutating data
        if (!id.equals(currentUser.getId())) {
            throw new RuntimeException("Access Denied: You do not have permission to modify this profile.");
        }

        User existingUser = userRepository.findById(id);
        if (existingUser == null) {
            throw new RuntimeException("User not found with id: " + id);
        }

        // Apply modifications safely knowing ownership is validated
        existingUser.setEmail(userUpdate.getEmail());
        existingUser.setBio(userUpdate.getBio());

        return userRepository.save(existingUser);
    }
}
