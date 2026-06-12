package com.demo.bola.repository;

import jakarta.annotation.PostConstruct;
import org.springframework.stereotype.Repository;
import com.demo.bola.model.User;

import java.util.HashMap;
import java.util.Map;

@Repository
public class UserRepository {

    // Simulating a database
    private final Map<Long, User> users = new HashMap<>();

    @PostConstruct
    public void init() {
        // ID 1: Attacker (Standard User)
        User attacker = new User();
        attacker.setId(1L);
        attacker.setUsername("user"); // Aligned with AuthController & Bash Script
        attacker.setEmail("attacker@test.com");
        attacker.setBio("Standard User");
        attacker.setAdmin(false);

        // ID 2: Victim User
        User victim = new User();
        victim.setId(2L);
        victim.setUsername("victim"); // Aligned with AuthController & Bash Script
        victim.setEmail("victim@test.com");
        victim.setBio("Victim's Private Bio");
        victim.setAdmin(false);

        // ID 3: System Administrator (Optional, kept for complete role mapping)
        User admin = new User();
        admin.setId(3L);
        admin.setUsername("admin");
        admin.setEmail("admin@test.com");
        admin.setBio("Administrator");
        admin.setAdmin(true);

        users.put(1L, attacker);
        users.put(2L, victim);
        users.put(3L, admin);
    }

    public User findById(Long id) {
        return users.get(id);
    }

    /**
     * Required for BOLA mitigation: Allows the controller to look up 
     * who the caller is based on their validated JWT subject claim.
     */
    public User findByUsername(String username) {
        return users.values().stream()
                .filter(user -> user.getUsername().equalsIgnoreCase(username))
                .findFirst()
                .orElse(null);
    }

    public User save(User user) {
        System.out.println("Saving User ID: " + user.getId());
        users.put(user.getId(), user);
        return user;
    }
}