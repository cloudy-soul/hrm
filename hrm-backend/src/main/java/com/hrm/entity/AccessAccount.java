package com.hrm.entity;

import jakarta.persistence.*;
import lombok.Data;
import com.fasterxml.jackson.annotation.*;

@Entity
@Table(name = "access_accounts")
@Data  // ← KEEP THIS!
@Inheritance(strategy = InheritanceType.JOINED)
public class AccessAccount {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(unique = true, nullable = false)
    private String username;
    
    @Column(nullable = false)
    @JsonIgnore
    private String password;
    
    @Column(unique = true, nullable = false)
    private String email;
    
    @Column(name = "first_name")
    @JsonProperty("firstName")
    private String firstName;
    
    @Column(name = "last_name")
    @JsonProperty("lastName")
    private String lastName;
    
    private String phone;
    private String role; // "EMPLOYEE" or "ADMIN"
    
    @Column(name = "is_active")
    @JsonProperty("isActive")
    private boolean isActive = true;

    @Column(name = "reset_token")
    private String resetToken;

    @Column(name = "reset_token_expiry")
    private java.time.LocalDateTime resetTokenExpiry;



    
}