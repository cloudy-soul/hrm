package com.hrm.controller;

import com.hrm.entity.*;
import com.hrm.service.AuthService;
import com.hrm.service.AuditLogService;
import com.hrm.service.LeaveRequestService;
import com.hrm.service.WorkService;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

import org.springframework.http.ResponseEntity;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

import java.util.List;

@RestController
@RequestMapping("/api/admin")
@CrossOrigin("*")
public class AdminController {

    private final AuthService authService;
    private final LeaveRequestService leaveRequestService;
    private final WorkService workService;
    private final AuditLogService auditLogService;

    public AdminController(AuthService authService, LeaveRequestService leaveRequestService, WorkService workService, AuditLogService auditLogService) {
        this.authService = authService;
        this.leaveRequestService = leaveRequestService;
        this.workService = workService;
        this.auditLogService = auditLogService;
    }

    @PostMapping("/users/{id}/approve")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> approveRegistration(@PathVariable Long id, Authentication authentication) {
        authService.activateAccount(id);
        auditLogService.logAction("APPROVE_REGISTRATION", authentication.getName(), id, "USER", "Approved user registration");
        return ResponseEntity.ok(new SuccessResponse("User account approved successfully."));
    }

    @PutMapping("/users/{id}/deactivate")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> deactivateUser(@PathVariable Long id, Authentication authentication) {
        authService.deactivateAccount(id);
        auditLogService.logAction("DEACTIVATE_USER", authentication.getName(), id, "USER", "Deactivated user account");
        return ResponseEntity.ok(new SuccessResponse("User account deactivated successfully."));
    }

    @DeleteMapping("/users/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> deleteUser(@PathVariable Long id, Authentication authentication) {
        authService.deleteUser(id, authentication);
        auditLogService.logAction("DELETE_USER", authentication.getName(), id, "USER", "Deleted user account");
        return ResponseEntity.ok(new SuccessResponse("User account deleted successfully."));
    }

    @PutMapping("/admins/{id}/promote")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> promoteAdmin(@PathVariable Long id, Authentication authentication) {
        authService.promoteToSuperAdmin(id, authentication);
        auditLogService.logAction("PROMOTE_ADMIN", authentication.getName(), id, "USER", "Promoted user to SUPER ADMIN");
        return ResponseEntity.ok(new SuccessResponse("Admin promoted to SUPER successfully."));
    }

    // Endpoint for an admin to view all accounts pending registration approval
    @GetMapping("/users/pending-approval")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> getPendingApprovals() {
        List<AccessAccount> pendingAccounts = authService.getPendingApprovals();
        return ResponseEntity.ok(pendingAccounts);
    }

    // Endpoint for an admin to view ALL leave requests (history)
    @GetMapping("/leave-requests")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> getAllLeaveRequests() {
        return ResponseEntity.ok(leaveRequestService.getAllLeaveRequests());
    }

     // Change Password for Admin
    @PutMapping("/{id}/change-password")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> changePassword(@PathVariable Long id, @Valid @RequestBody ChangePasswordRequest request) {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        String currentUsername = authentication.getName();
        
        // Verify the logged-in admin is changing their own password
        AccessAccount currentUser = authService.findUserByUsername(currentUsername);
        
        if (!currentUser.getId().equals(id)) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(new ApiResponse<>("You can only change your own password", null));
        }

        try {
            // Use AuthService to handle verification and encoding
            authService.changePassword(id, request.getCurrentPassword(), request.getNewPassword());
            return ResponseEntity.ok(new ApiResponse<>("Password changed successfully", null));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new ApiResponse<>(e.getMessage(), null));
        }
    }

    @PutMapping("/users/{id}/reset-password")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> resetUserPassword(@PathVariable Long id, @Valid @RequestBody ResetPasswordRequest request, Authentication authentication) {
        try {
            authService.adminResetPassword(id, request.getNewPassword(), authentication);
            auditLogService.logAction("RESET_PASSWORD", authentication.getName(), id, "USER", "Admin reset user password");
            return ResponseEntity.ok(new SuccessResponse("Password reset successfully"));
        } catch (SecurityException e) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(new ErrorResponse(e.getMessage()));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new ErrorResponse(e.getMessage()));
        }
    }

    public static class ChangePasswordRequest {
        @NotBlank(message = "Current password is required")
        private String currentPassword;

        @NotBlank(message = "New password is required")
        @Size(min = 8, message = "Password must be at least 8 characters long")
        @Pattern(regexp = "^(?=.*[A-Z])(?=.*\\d)(?=.*[\\W_]).{8,}$", 
                 message = "Password must contain at least one uppercase letter, one number, and one special character")
        private String newPassword;

        public String getCurrentPassword() { return currentPassword; }
        public void setCurrentPassword(String currentPassword) { this.currentPassword = currentPassword; }

        public String getNewPassword() { return newPassword; }
        public void setNewPassword(String newPassword) { this.newPassword = newPassword; }
    }

    public static class ResetPasswordRequest {
        @NotBlank(message = "New password is required")
        @Size(min = 8, message = "Password must be at least 8 characters long")
        @Pattern(regexp = "^(?=.*[A-Z])(?=.*\\d)(?=.*[\\W_]).{8,}$", 
                 message = "Password must contain at least one uppercase letter, one number, and one special character")
        private String newPassword;

        public String getNewPassword() { return newPassword; }
        public void setNewPassword(String newPassword) { this.newPassword = newPassword; }
    }

    // Endpoint for an admin to view all pending leave requests
    @GetMapping("/leave-requests/pending")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> getPendingLeaveRequests() {
        List<LeaveRequest> requests = leaveRequestService.getPendingLeaveRequests();
        return ResponseEntity.ok(requests);
    }

    // Endpoint for an admin to approve a leave request
    @PostMapping("/leave-requests/{id}/approve")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> approveLeaveRequest(@PathVariable Long id, Authentication authentication) {
        LeaveRequest updatedRequest = leaveRequestService.approveLeaveRequest(id);
        auditLogService.logAction("APPROVE_LEAVE_REQUEST", authentication.getName(), id, "LEAVE_REQUEST", "Approved leave request");
        return ResponseEntity.ok(new ApiResponse<>("Leave request approved", updatedRequest));
    }

    // Endpoint for an admin to reject a leave request
    @PostMapping("/leave-requests/{id}/reject")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> rejectLeaveRequest(@PathVariable Long id, Authentication authentication) {
        LeaveRequest updatedRequest = leaveRequestService.rejectLeaveRequest(id);
        auditLogService.logAction("REJECT_LEAVE_REQUEST", authentication.getName(), id, "LEAVE_REQUEST", "Rejected leave request");
        return ResponseEntity.ok(new ApiResponse<>("Leave request rejected", updatedRequest));
    }

    // --- New Endpoints for Missing Requirements ---

    // 3. List all employees
    @GetMapping("/employees")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<List<Employee>> getAllEmployees() {
        return ResponseEntity.ok(workService.getAllEmployees());
    }

    // 8. Search employee profile
    @GetMapping("/employees/search")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<List<Employee>> searchEmployees(@RequestParam String query) {
        return ResponseEntity.ok(workService.searchEmployees(query));
    }

    // 4. List all departments
    @GetMapping("/departments")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<List<Department>> getAllDepartments() {
        return ResponseEntity.ok(workService.getAllDepartments());
    }

    @PostMapping("/departments")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Department> createDepartment(@RequestBody Department department) {
        return ResponseEntity.ok(workService.createDepartment(department));
    }

    // 5. List all teams
    @GetMapping("/teams")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<List<Team>> getAllTeams() {
        return ResponseEntity.ok(workService.getAllTeams());
    }

    @PostMapping("/teams")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Team> createTeam(@RequestBody Team team) {
        return ResponseEntity.ok(workService.createTeam(team));
    }

    // 6. List all projects
    @GetMapping("/projects")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<List<Project>> getAllProjects() {
        return ResponseEntity.ok(workService.getAllProjects());
    }

    @PostMapping("/projects")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Project> createProject(@RequestBody Project project) {
        return ResponseEntity.ok(workService.createProject(project));
    }

    // 7. List all tasks
    @GetMapping("/tasks")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<List<Task>> getAllTasks() {
        return ResponseEntity.ok(workService.getAllTasks());
    }

    @PostMapping("/tasks")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Task> createTask(@RequestBody Task task) {
        return ResponseEntity.ok(workService.createTask(task));
    }

    // 9. View Audit Logs
    @GetMapping("/audit-logs")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<List<AuditLog>> getAuditLogs() {
        return ResponseEntity.ok(auditLogService.findAllAuditLogs());
    }
}