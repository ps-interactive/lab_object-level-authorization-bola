package com.demo.bola.controller;

import com.demo.bola.model.User;
import com.demo.bola.repository.UserRepository;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/users")
public class UserController {

    private final UserRepository userRepository;

    public UserController(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    // =====================================================
    // VULNERABLE ENDPOINT (READ BOLA)
    // =====================================================
    // Anyone with a valid JWT can change the {id} in the URL
    // (e.g., from /api/users/1 to /api/users/2) and view
    // another user's private profile.
    // =====================================================
    @GetMapping("/{id}")
    public User getUser(@PathVariable("id") Long id) {
        return userRepository.findById(id);
    }

    // =====================================================
    // VULNERABLE ENDPOINT (WRITE BOLA)
    // =====================================================
    // BOLA VULNERABILITY:
    // The endpoint trusts the {id} from the path blindly.
    // An attacker logged in as User 1 can send a PUT request
    // to /api/users/2 and overwrite User 2's data.
    //
    // Learners must fix this by validating resource ownership.
    // =====================================================
    @PutMapping("/{id}")
    public User updateUser(
            @PathVariable("id") Long id,
            @RequestBody User userUpdate
    ) {
        User existingUser = userRepository.findById(id);
        if (existingUser == null) {
            throw new RuntimeException("User not found with id: " + id);
        }

        // Mass assignment is not the focus here; we only update standard fields,
        // but we are updating them on an arbitrary user's ID!
        existingUser.setEmail(userUpdate.getEmail());
        existingUser.setBio(userUpdate.getBio());

        return userRepository.save(existingUser);
    }
}
