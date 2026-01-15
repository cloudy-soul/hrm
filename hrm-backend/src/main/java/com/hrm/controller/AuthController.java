package com.hrm.controller;

import com.fasterxml.jackson.annotation.JsonProperty;
import com.hrm.config.JwtUtil;
import com.hrm.entity.AccessAccount;
import com.hrm.entity.Admin;
import com.hrm.entity.Employee;
import com.hrm.service.AuthService;
import com.hrm.service.UserDetailsServiceImpl;
import com.hrm.service.CustomUserDetails;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@CrossOrigin("*")
public class AuthController {
    
    private final AuthService authService;
    private final JwtUtil jwtUtil;
    private final UserDetailsServiceImpl userDetailsService;
    private final AuthenticationManager authenticationManager;
    
    public AuthController(AuthService authService, JwtUtil jwtUtil, UserDetailsServiceImpl userDetailsService, AuthenticationManager authenticationManager) {
        this.authService = authService;
        this.jwtUtil = jwtUtil;
        this.userDetailsService = userDetailsService;
        this.authenticationManager = authenticationManager;
    }
   
   @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody LoginRequest request) {
        // Use Spring Security's AuthenticationManager
        Authentication authentication = authenticationManager.authenticate(
            new UsernamePasswordAuthenticationToken(request.getUsername(), request.getPassword())
        );
        
        CustomUserDetails userDetails = (CustomUserDetails) authentication.getPrincipal();
        AccessAccount account = userDetails.getAccount();
        final String jwt = jwtUtil.generateToken(userDetails);

        return ResponseEntity.ok(new JwtResponse(jwt, account));
}
    
    @PostMapping("/register")
    public ResponseEntity<?> register(@RequestBody RegistrationRequest request) {
        // Determine the role and instantiate the correct entity type (Employee or Admin)
        // This is crucial for the JOINED inheritance strategy to work correctly.
        AccessAccount account;
        String role = (request.getRole() != null && !request.getRole().isEmpty())
                        ? request.getRole().toUpperCase()
                        : "EMPLOYEE";

        if ("ADMIN".equals(role)) {
            account = new Admin();
        } else {
            account = new Employee();
        }

        account.setUsername(request.getUsername());
        account.setPassword(request.getPassword()); // Explicitly set the password so it's not null
        account.setEmail(request.getEmail());
        account.setFirstName(request.getFirstName());
        account.setLastName(request.getLastName());
        account.setRole(role);
        
        if (account instanceof Employee && request.getSalary() != null) {
            ((Employee) account).setSalary(request.getSalary());
        }

        AccessAccount savedAccount = authService.register(account, request.getDepartmentId(), request.getTeamId());
        return ResponseEntity.status(HttpStatus.CREATED) //
                .body(new ApiResponse<>("Registration successful", savedAccount));
    }
    
    @GetMapping("/verify/{id}")
    public ResponseEntity<?> verifyAccount(@PathVariable Long id) {
        return ResponseEntity.ok(new SuccessResponse("Account verified successfully"));
    }
    
    @PostMapping("/logout")
    public ResponseEntity<?> logout() {
        return ResponseEntity.ok(new SuccessResponse("Logged out successfully"));
    }
    

    @PostMapping("/forgot-password")
    public ResponseEntity<?> forgotPassword(@RequestParam String email) {
        String token = authService.initiatePasswordReset(email);
        return ResponseEntity.ok(new ApiResponse<>("Password reset token generated", token));
    }

    @PostMapping("/reset-password")
    public ResponseEntity<?> resetPassword(@RequestParam String token, @RequestParam String newPassword) {
        authService.resetPassword(token, newPassword);
        return ResponseEntity.ok(new SuccessResponse("Password reset successfully"));
    }

    // DTO for Registration Request
    public static class RegistrationRequest {
        private String username;
        private String password;
        private String email;
        
        @JsonProperty("first_name")
        private String firstName;
        
        @JsonProperty("last_name")
        private String lastName;
        private String role;
        private Long departmentId;
        private Long teamId;
        private Double salary;

        // Getters and Setters
        public String getUsername() { return username; }
        public void setUsername(String username) { this.username = username; }
        public String getPassword() { return password; }
        public void setPassword(String password) { this.password = password; }
        public String getEmail() { return email; }
        public void setEmail(String email) { this.email = email; }
        public String getFirstName() { return firstName; }
        public void setFirstName(String firstName) { this.firstName = firstName; }
        public String getLastName() { return lastName; }
        public void setLastName(String lastName) { this.lastName = lastName; }
        public String getRole() { return role; }
        public void setRole(String role) { this.role = role; }
        public Long getDepartmentId() { return departmentId; }
        public void setDepartmentId(Long departmentId) { this.departmentId = departmentId; }
        public Long getTeamId() { return teamId; }
        public void setTeamId(Long teamId) { this.teamId = teamId; }
        public Double getSalary() { return salary; }
        public void setSalary(Double salary) { this.salary = salary; }
    }
}