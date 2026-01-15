package com.hrm.service;

import com.hrm.controller.ProfileController.UpdateProfileRequest;
import com.hrm.entity.Admin;
import com.hrm.entity.Employee;
import com.hrm.entity.Department;
import com.hrm.entity.Team;
import com.hrm.entity.AccessAccount;
import com.hrm.repository.AccessAccountRepository;
import com.hrm.repository.DepartmentRepository;
import com.hrm.repository.TeamRepository;
import org.springframework.security.crypto.password.PasswordEncoder;  // ADD THIS IMPORT
import org.springframework.stereotype.Service;
import org.springframework.security.core.Authentication;
import com.hrm.service.CustomUserDetails;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.UUID;
import java.time.LocalDateTime;
import java.util.Optional;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

@Service
public class AuthService {
    
    private static final Logger logger = LoggerFactory.getLogger(AuthService.class);
    private final AccessAccountRepository accountRepository;  // KEEP THIS NAME
    private final DepartmentRepository departmentRepository;
    private final TeamRepository teamRepository;
    private final PasswordEncoder passwordEncoder;

    @PersistenceContext
    private EntityManager entityManager;

    public AuthService(AccessAccountRepository accountRepository, DepartmentRepository departmentRepository, TeamRepository teamRepository, PasswordEncoder passwordEncoder) {
        this.accountRepository = accountRepository;
        this.departmentRepository = departmentRepository;
        this.teamRepository = teamRepository;
        this.passwordEncoder = passwordEncoder;
    }

    public AccessAccount findUserByUsername(String username) {
        return accountRepository.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("User not found"));
    }
    
    // KEEP ONLY THIS REGISTER METHOD (remove the other one)
    public AccessAccount register(AccessAccount account, Long departmentId, Long teamId) {
        // Check if username/email exists
        Optional<AccessAccount> existingByUsername = accountRepository.findByUsername(account.getUsername());
        if (existingByUsername.isPresent()) {
            throw new RuntimeException("Username already exists");
        }
        
        Optional<AccessAccount> existingByEmail = accountRepository.findByEmail(account.getEmail());
        if (existingByEmail.isPresent()) {
            throw new RuntimeException("Email already exists");
        }
        
        String role = account.getRole() != null ? account.getRole().toUpperCase() : "EMPLOYEE";
        account.setRole(role);

        // If the account is an Employee, handle department and team assignment
        if (account instanceof Employee) {
            Employee employee = (Employee) account;
            if (departmentId != null) {
                Department department = departmentRepository.findById(departmentId)
                        .orElseThrow(() -> new RuntimeException("Department not found"));
                employee.setDepartment(department);
            }
            if (teamId != null) {
                Team team = teamRepository.findById(teamId)
                        .orElseThrow(() -> new RuntimeException("Team not found"));
                employee.setTeam(team);
            }
        }

        // Common properties are already set via JSON binding
        // But we must encode the password
        account.setPassword(passwordEncoder.encode(account.getPassword()));  // ENCODE PASSWORD

        // The incoming JSON might not have role, so we ensure it's set.
        if (account.getRole() == null) {
            if (account instanceof Admin) {
                account.setRole("ADMIN");
            } else {
                account.setRole("EMPLOYEE");
            }
        }

        // Set account to inactive by default so it requires admin approval
        account.setActive(false);
        
        // Save to database
        // By saving the specific subclass, Hibernate will populate both tables
        AccessAccount savedAccount = accountRepository.save(account);

        // Re-fetch the account to ensure all associations (like department and team) are fully loaded for the response.
        return accountRepository.findById(savedAccount.getId()).orElse(savedAccount);
    }

    public AccessAccount updateProfile(Long accountId, UpdateProfileRequest request) {
        AccessAccount account = accountRepository.findById(accountId)
                .orElseThrow(() -> new RuntimeException("Account not found"));

        // Check if the new email is already taken by another user
        if (request.getEmail() != null && !request.getEmail().equalsIgnoreCase(account.getEmail())) {
            accountRepository.findByEmail(request.getEmail()).ifPresent(existing -> {
                throw new RuntimeException("Email already in use");
            });
            account.setEmail(request.getEmail());
        }

        account.setFirstName(request.getFirstName());
        account.setLastName(request.getLastName());
        account.setPhone(request.getPhone());

        return accountRepository.save(account);
    }

    public void changePassword(Long accountId, String oldPassword, String newPassword) {
        AccessAccount account = accountRepository.findById(accountId)
                .orElseThrow(() -> new RuntimeException("Account not found"));

        // 1. Verify the old password
        if (!passwordEncoder.matches(oldPassword, account.getPassword())) {
            throw new RuntimeException("Incorrect old password");
        }

        // 2. Encode and set the new password
        account.setPassword(passwordEncoder.encode(newPassword));

        accountRepository.save(account);
    }

    @Transactional
    public void activateAccount(Long id) {
        AccessAccount account = accountRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Account not found with id: " + id));

        // Ensure Admin record exists if role is ADMIN (Self-healing check)
        if ("ADMIN".equals(account.getRole())) {
            Number count = (Number) entityManager.createNativeQuery("SELECT COUNT(*) FROM admin WHERE account_id = :id")
                    .setParameter("id", id)
                    .getSingleResult();
            if (count.longValue() == 0) {
                entityManager.createNativeQuery("INSERT INTO admin (account_id, admin_level) VALUES (:id, 'STANDARD')")
                        .setParameter("id", id)
                        .executeUpdate();
            }
        }

        account.setActive(true);
        accountRepository.save(account);
    }

    @Transactional
    public void deleteUser(Long idToDelete, Authentication authentication) {
        AccessAccount accountToDelete = accountRepository.findById(idToDelete)
                .orElseThrow(() -> new RuntimeException("User to delete not found with id: " + idToDelete));

        CustomUserDetails userDetails = (CustomUserDetails) authentication.getPrincipal();
        Long currentAdminId = userDetails.getAccount().getId();

        if (idToDelete.equals(currentAdminId)) {
            throw new RuntimeException("Admins cannot delete their own account.");
        }

        // If the target is an Employee, any Admin can delete them.
        if (accountToDelete instanceof Employee) {
            accountRepository.delete(accountToDelete);
            return;
        }

        // If the target is an Admin, we must check the hierarchy.
        if (accountToDelete instanceof Admin) {
            Admin adminToDelete = (Admin) accountToDelete;
            
            // Reload current admin to ensure we have the correct subclass (Admin)
            AccessAccount currentAdminAccount = accountRepository.findById(currentAdminId)
                    .orElseThrow(() -> new RuntimeException("Authenticated admin not found."));

            if (!(currentAdminAccount instanceof Admin)) {
                throw new SecurityException("Current user is not an Admin.");
            }
            Admin currentAdmin = (Admin) currentAdminAccount;

            // A SUPER admin can delete a STANDARD admin. No one can delete a SUPER admin.
            // Compare strings directly since getAdminLevel() returns a String, not an Enum.
            if ("SUPER".equals(currentAdmin.getAdminLevel()) && "STANDARD".equals(adminToDelete.getAdminLevel())) {
                accountRepository.delete(adminToDelete);
            } else {
                throw new SecurityException("Insufficient privileges. Admins can only be deleted by admins with a higher level.");
            }
        }
    }

    @Transactional
    public void promoteToSuperAdmin(Long idToPromote, Authentication authentication) {
        AccessAccount accountToPromote = accountRepository.findById(idToPromote)
                .orElseThrow(() -> new RuntimeException("User not found with id: " + idToPromote));

        if (!(accountToPromote instanceof Admin)) {
            throw new RuntimeException("User is not an Admin and cannot be promoted to Super Admin.");
        }

        // Get the currently authenticated admin from the security context
        CustomUserDetails userDetails = (CustomUserDetails) authentication.getPrincipal();
        
        // Reload current admin to ensure we have the correct subclass (Admin)
        AccessAccount currentAdminAccount = accountRepository.findById(userDetails.getAccount().getId())
                .orElseThrow(() -> new RuntimeException("Authenticated admin not found."));

        if (!(currentAdminAccount instanceof Admin)) {
            throw new SecurityException("Current user is not an Admin.");
        }
        Admin currentAdmin = (Admin) currentAdminAccount;
        Admin targetAdmin = (Admin) accountToPromote;

        if (!"SUPER".equals(currentAdmin.getAdminLevel())) {
            throw new SecurityException("Insufficient privileges. Only SUPER admins can promote others.");
        }

        targetAdmin.setAdminLevel("SUPER");
        accountRepository.save(targetAdmin);
    }

    public void deactivateAccount(Long id) {
        AccessAccount account = accountRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Account not found with id: " + id));
        account.setActive(false);
        accountRepository.save(account);
    }

    public List<AccessAccount> getPendingApprovals() {
        // Find all accounts that are not yet active
        return accountRepository.findByIsActive(false);
    }

    public String initiatePasswordReset(String email) {
        AccessAccount account = accountRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found with email: " + email));

        String token = UUID.randomUUID().toString();
        account.setResetToken(token);
        account.setResetTokenExpiry(LocalDateTime.now().plusHours(1)); // Token valid for 1 hour
        accountRepository.save(account);

        // In a real application, send this token via email.
        // For demonstration, we print it to the console.
        return token;
    }

    public void resetPassword(String token, String newPassword) {
        AccessAccount account = accountRepository.findByResetToken(token)
                .orElseThrow(() -> new RuntimeException("Invalid password reset token"));

        if (account.getResetTokenExpiry().isBefore(LocalDateTime.now())) {
            throw new RuntimeException("Token has expired");
        }

        account.setPassword(passwordEncoder.encode(newPassword));
        account.setResetToken(null);
        account.setResetTokenExpiry(null);
        accountRepository.save(account);
    }

    @Transactional
    public void adminResetPassword(Long targetId, String newPassword, Authentication authentication) {
        AccessAccount targetAccount = accountRepository.findById(targetId)
                .orElseThrow(() -> new RuntimeException("User not found with id: " + targetId));

        CustomUserDetails userDetails = (CustomUserDetails) authentication.getPrincipal();
        Long requesterId = userDetails.getAccount().getId();
        
        AccessAccount requesterAccount = accountRepository.findById(requesterId)
                .orElseThrow(() -> new RuntimeException("Authenticated admin not found."));

        if (targetAccount instanceof Admin) {
            if (!(requesterAccount instanceof Admin)) {
                 throw new SecurityException("Only Admins can perform this action.");
            }
            Admin requesterAdmin = (Admin) requesterAccount;
            
            if (!"SUPER".equals(requesterAdmin.getAdminLevel())) {
                 throw new SecurityException("Insufficient privileges. Only SUPER admins can reset other admins' passwords.");
            }
        }
        
        targetAccount.setPassword(passwordEncoder.encode(newPassword));
        accountRepository.save(targetAccount);
    }
}