# BOLA Authorization Fix Exercise
Broken Object Level Authorization - an unauthorized user can get access to another user's data and read it, modify it, or delete it.

## Learning Objective
Prevent Broken Object Level Authorization vulnerabilities by enforcing strict resource ownership validation.   

# Vulnerability

The current endpoint trusts the ID parameter from the URL path blindly without verifying if the authenticated user owns that specific resource:

```java
@PutMapping("/{id}")
public User updateUser(
        @PathVariable("id") Long id,
        @RequestBody User userUpdate
) {
    User existingUser = userRepository.findById(id);
    if (existingUser == null) {
        throw new RuntimeException("User not found with id: " + id);
    }

    existingUser.setEmail(userUpdate.getEmail());
    existingUser.setBio(userUpdate.getBio());
    
    return userRepository.save(existingUser);
}
```
##### Example attack path:
An attacker authenticated with User ID 1 issues a request targeting User ID 2:
```ruby
PUT /api/users/2
```
# Your Task   
Implement **resource ownership validation logic** within the controller.

The security validation **must**:
- Extract the authenticated user's identity from the Spring Security context.
- Query the repository to find the caller's true database record.
- Verify that the caller's true database ID matches the requested path {id} before allowing any read or write operation.

### 1. Refactor the Controller
Update the `updateUser()` (and `getUser()`) methods to dynamically resolve the security principal.

Retrieve the current user from the context and explicitly validate ownership boundaries:
```java
var authentication = SecurityContextHolder.getContext().getAuthentication();
String currentUsername = (String) authentication.getPrincipal();
User currentUser = userRepository.findByUsername(currentUsername);

if (!id.equals(currentUser.getId())) {
    throw new RuntimeException("Access Denied: You do not have permission to modify this profile.");
}
```

### 2. Then proceed to save the updated user only if the validation passes.
>**Important**: Do <b><u>not</u></b> use:
- Global URL path-matching regex for user IDs
- Hardcoded ID maps in the controller logic

The goal of this exercise is to practice **explicit object-level authorization** by validating the active security context against data layer entities.   

# Success Criteria
A cross-user modification payload submitted by an attacker with a regular `$ATTACKER_TOKEN`(User ID 1) targeting a different user path:
```ruby
PUT /api/users/2
```
**must** result in a strict authorization rejection:
- The server must refuse to update any fields on User ID 2.
- The server should return an explicit access denial exception/error.
- Important: but must STILL allow valid modifications when:
- User ID 1 updates /api/users/1 using `$ATTACKER_TOKEN`
- User ID 2 updates /api/users/2 using `$VICTIM_TOKEN`

> **Important**: After the fix, peer-to-peer data tampering across different object IDs must be strictly blocked.
