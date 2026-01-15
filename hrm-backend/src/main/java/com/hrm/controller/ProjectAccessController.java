package com.hrm.controller;

import com.hrm.entity.EmployeeProjectAccess;
import com.hrm.entity.Project;
import com.hrm.service.ProjectAccessService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/project-access")
public class ProjectAccessController {

    private final ProjectAccessService projectAccessService;

    public ProjectAccessController(ProjectAccessService projectAccessService) {
        this.projectAccessService = projectAccessService;
    }

    /**
     * Grant or update access for an employee to a project
     */
    @PostMapping("/grant")
    public ResponseEntity<?> grantAccess(@RequestBody GrantAccessRequest request) {
        try {
            EmployeeProjectAccess access = projectAccessService.grantAccess(
                    request.getEmployeeId(),
                    request.getProjectId(),
                    request.getAccessLevel(),
                    request.getAdminId()
            );
            return ResponseEntity.ok(new ApiResponse<>("Access granted successfully", mapToResponse(access)));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(new ErrorResponse(e.getMessage()));
        }
    }

    /**
     * Revoke access for an employee to a project
     */
    @DeleteMapping("/revoke")
    public ResponseEntity<?> revokeAccess(@RequestParam Long employeeId, @RequestParam Long projectId) {
        try {
            projectAccessService.revokeAccess(employeeId, projectId);
            return ResponseEntity.ok(new SuccessResponse("Access revoked successfully"));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(new ErrorResponse(e.getMessage()));
        }
    }

    /**
     * Check access level for an employee on a project
     */
    @GetMapping("/check")
    public ResponseEntity<?> checkAccess(@RequestParam Long employeeId, @RequestParam Long projectId) {
        try {
            EmployeeProjectAccess.AccessLevel accessLevel = projectAccessService.getAccessLevel(employeeId, projectId);
            return ResponseEntity.ok(new ApiResponse<>("Access level retrieved", new AccessLevelResponse(accessLevel)));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(new ErrorResponse(e.getMessage()));
        }
    }

    /**
     * Check if employee has read access
     */
    @GetMapping("/has-read")
    public ResponseEntity<?> hasReadAccess(@RequestParam Long employeeId, @RequestParam Long projectId) {
        try {
            boolean hasAccess = projectAccessService.hasReadAccess(employeeId, projectId);
            return ResponseEntity.ok(new ApiResponse<>("Access check completed", new AccessCheckResponse(hasAccess)));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(new ErrorResponse(e.getMessage()));
        }
    }

    /**
     * Check if employee has write access
     */
    @GetMapping("/has-write")
    public ResponseEntity<?> hasWriteAccess(@RequestParam Long employeeId, @RequestParam Long projectId) {
        try {
            boolean hasAccess = projectAccessService.hasWriteAccess(employeeId, projectId);
            return ResponseEntity.ok(new ApiResponse<>("Access check completed", new AccessCheckResponse(hasAccess)));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(new ErrorResponse(e.getMessage()));
        }
    }

    /**
     * Get all access records for a project
     */
    @GetMapping("/project/{projectId}")
    public ResponseEntity<?> getProjectAccessList(@PathVariable Long projectId) {
        try {
            List<EmployeeProjectAccess> accessList = projectAccessService.getProjectAccessList(projectId);
            List<ProjectAccessResponse> response = accessList.stream()
                    .map(this::mapToResponse)
                    .collect(Collectors.toList());
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(new ErrorResponse(e.getMessage()));
        }
    }

    /**
     * Get all access records for an employee
     */
    @GetMapping("/employee/{employeeId}")
    public ResponseEntity<?> getEmployeeAccessList(@PathVariable Long employeeId) {
        try {
            List<EmployeeProjectAccess> accessList = projectAccessService.getEmployeeAccessList(employeeId);
            List<ProjectAccessResponse> response = accessList.stream()
                    .map(this::mapToResponse)
                    .collect(Collectors.toList());
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(new ErrorResponse(e.getMessage()));
        }
    }

    /**
     * Get all projects accessible to an employee
     */
    @GetMapping("/accessible-projects/{employeeId}")
    public ResponseEntity<?> getAccessibleProjects(@PathVariable Long employeeId) {
        try {
            List<Project> projects = projectAccessService.getAccessibleProjects(employeeId);
            List<AccessibleProjectResponse> response = projects.stream()
                    .map(this::mapToProjectResponse)
                    .collect(Collectors.toList());
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(new ErrorResponse(e.getMessage()));
        }
    }

    private ProjectAccessResponse mapToResponse(EmployeeProjectAccess access) {
        ProjectAccessResponse response = new ProjectAccessResponse();
        response.setId(access.getId());
        response.setEmployeeId(access.getEmployee().getId());
        response.setEmployeeName(access.getEmployee().getFirstName() + " " + access.getEmployee().getLastName());
        response.setProjectId(access.getProject().getId());
        response.setProjectName(access.getProject().getName());
        response.setAccessLevel(access.getAccessLevel());
        response.setGrantedAt(access.getGrantedAt());
        if (access.getGrantedBy() != null) {
            response.setGrantedBy(access.getGrantedBy().getUsername());
        }
        return response;
    }

    private AccessibleProjectResponse mapToProjectResponse(Project project) {
        AccessibleProjectResponse response = new AccessibleProjectResponse();
        response.setId(project.getId());
        response.setName(project.getName());
        response.setDescription(project.getDescription());
        response.setStatus(project.getStatus());
        return response;
    }

    // DTOs
    public static class GrantAccessRequest {
        private Long employeeId;
        private Long projectId;
        private EmployeeProjectAccess.AccessLevel accessLevel;
        private Long adminId;

        public Long getEmployeeId() { return employeeId; }
        public void setEmployeeId(Long employeeId) { this.employeeId = employeeId; }
        public Long getProjectId() { return projectId; }
        public void setProjectId(Long projectId) { this.projectId = projectId; }
        public EmployeeProjectAccess.AccessLevel getAccessLevel() { return accessLevel; }
        public void setAccessLevel(EmployeeProjectAccess.AccessLevel accessLevel) { this.accessLevel = accessLevel; }
        public Long getAdminId() { return adminId; }
        public void setAdminId(Long adminId) { this.adminId = adminId; }
    }

    public static class ProjectAccessResponse {
        private Long id;
        private Long employeeId;
        private String employeeName;
        private Long projectId;
        private String projectName;
        private EmployeeProjectAccess.AccessLevel accessLevel;
        private String grantedBy;
        private LocalDateTime grantedAt;

        public Long getId() { return id; }
        public void setId(Long id) { this.id = id; }
        public Long getEmployeeId() { return employeeId; }
        public void setEmployeeId(Long employeeId) { this.employeeId = employeeId; }
        public String getEmployeeName() { return employeeName; }
        public void setEmployeeName(String employeeName) { this.employeeName = employeeName; }
        public Long getProjectId() { return projectId; }
        public void setProjectId(Long projectId) { this.projectId = projectId; }
        public String getProjectName() { return projectName; }
        public void setProjectName(String projectName) { this.projectName = projectName; }
        public EmployeeProjectAccess.AccessLevel getAccessLevel() { return accessLevel; }
        public void setAccessLevel(EmployeeProjectAccess.AccessLevel accessLevel) { this.accessLevel = accessLevel; }
        public String getGrantedBy() { return grantedBy; }
        public void setGrantedBy(String grantedBy) { this.grantedBy = grantedBy; }
        public LocalDateTime getGrantedAt() { return grantedAt; }
        public void setGrantedAt(LocalDateTime grantedAt) { this.grantedAt = grantedAt; }
    }

    public static class AccessLevelResponse {
        private EmployeeProjectAccess.AccessLevel accessLevel;

        public AccessLevelResponse(EmployeeProjectAccess.AccessLevel accessLevel) {
            this.accessLevel = accessLevel;
        }

        public EmployeeProjectAccess.AccessLevel getAccessLevel() { return accessLevel; }
        public void setAccessLevel(EmployeeProjectAccess.AccessLevel accessLevel) { this.accessLevel = accessLevel; }
    }

    public static class AccessCheckResponse {
        private boolean hasAccess;

        public AccessCheckResponse(boolean hasAccess) {
            this.hasAccess = hasAccess;
        }

        public boolean isHasAccess() { return hasAccess; }
        public void setHasAccess(boolean hasAccess) { this.hasAccess = hasAccess; }
    }

    public static class AccessibleProjectResponse {
        private Long id;
        private String name;
        private String description;
        private Project.ProjectStatus status;

        public Long getId() { return id; }
        public void setId(Long id) { this.id = id; }
        public String getName() { return name; }
        public void setName(String name) { this.name = name; }
        public String getDescription() { return description; }
        public void setDescription(String description) { this.description = description; }
        public Project.ProjectStatus getStatus() { return status; }
        public void setStatus(Project.ProjectStatus status) { this.status = status; }
    }
}
