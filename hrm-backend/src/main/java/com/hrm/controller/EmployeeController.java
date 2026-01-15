package com.hrm.controller;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.Map; 
import java.util.stream.Collectors;

import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.hrm.entity.Employee;
import com.hrm.repository.EmployeeRepository;
import com.hrm.service.AuthService;
import com.hrm.service.EmployeeService;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

@RestController
@RequestMapping("/api/employees")
public class EmployeeController {
    
    private final EmployeeService employeeService;
    private final AuthService authService;
    private final EmployeeRepository employeeRepository;

    public EmployeeController(EmployeeService employeeService, AuthService authService, EmployeeRepository employeeRepository) {
        this.employeeService = employeeService;
        this.authService = authService;
        this.employeeRepository = employeeRepository;
    }
    // Get all employees
    @GetMapping
    public ResponseEntity<?> getAllEmployees() {
        List<Employee> employeeList = employeeService.getAllEmployees();
        List<EmployeeResponse> employees = employeeList.stream().map(this::mapToResponse).collect(Collectors.toList());
        return ResponseEntity.ok(new ApiResponse<>("Employees retrieved successfully", employees));
    }
    
    // Get employee by ID (if service has this method, add it to EmployeeService first)
    @GetMapping("/{id}")
    public ResponseEntity<?> getEmployeeById(@PathVariable Long id) {
        Employee employee = employeeService.getEmployeeById(id);
        return ResponseEntity.ok(new ApiResponse<>("Employee retrieved successfully", mapToResponse(employee)));
    }
    // get employees by username
    @GetMapping("/username/{username}")
    public ResponseEntity<?> getEmployeesByUsername(@PathVariable String username) {
        Employee employee = employeeService.getEmployeeByUsername(username);
        return ResponseEntity.ok(new ApiResponse<>("Employee retrieved successfully", mapToResponse(employee)));
    }
    // Get employees by department
    @GetMapping("/department/{departmentId}")
    public ResponseEntity<?> getEmployeesByDepartment(@PathVariable Long departmentId) {
        List<Employee> list = employeeService.getEmployeesByDepartment(departmentId);
        List<EmployeeResponse> employees = list.stream().map(this::mapToResponse).collect(Collectors.toList());
        return ResponseEntity.ok(new ApiResponse<>("Employees in department retrieved successfully", employees));
    }

    // Get team for a specific employee
    @GetMapping("/{id}/teams")
    public ResponseEntity<?> getEmployeeTeam(@PathVariable Long id) {
        Employee employee = employeeService.getEmployeeById(id);
        if (employee.getTeam() == null) {
            return ResponseEntity.ok(new ApiResponse<>("Employee is not assigned to any team", null));
        }
        // We can reuse the TeamResponse from TeamController if accessible, or return a simple map/object
        return ResponseEntity.ok(new ApiResponse<>("Employee team retrieved successfully", Map.of("id", employee.getTeam().getId(), "name", employee.getTeam().getName())));
    }
    
    // Get employees by team
    @GetMapping("/team/{teamId}")
    public ResponseEntity<?> getEmployeesByTeam(@PathVariable Long teamId) {
        List<Employee> list = employeeService.getEmployeesByTeam(teamId);
        List<EmployeeResponse> employees = list.stream().map(this::mapToResponse).collect(Collectors.toList());
        return ResponseEntity.ok(new ApiResponse<>("Employees in team retrieved successfully", employees));
    }
    
    // Update employee
    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> updateEmployee(@PathVariable Long id, @Valid @RequestBody EmployeeRequest request) {
        Employee updated = employeeService.updateEmployeeFromRequest(id, request);
        return ResponseEntity.ok(new ApiResponse<>("Employee updated successfully", mapToResponse(updated)));
    }
    
    // Change Password
    @PutMapping("/{id}/change-password")
    @PreAuthorize("isAuthenticated()")
    public ResponseEntity<?> changePassword(@PathVariable Long id, @Valid @RequestBody ChangePasswordRequest request) {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        String currentUsername = authentication.getName();
        
        Employee employee = employeeService.getEmployeeById(id);
        
        if (!employee.getUsername().equals(currentUsername)) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(new ApiResponse<>("You can only change your own password", null));
        }

        try {
            authService.changePassword(id, request.getCurrentPassword(), request.getNewPassword());
            return ResponseEntity.ok(new ApiResponse<>("Password changed successfully", null));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new ApiResponse<>(e.getMessage(), null));
        }
    }

    // Delete employee
    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> deleteEmployee(@PathVariable Long id) {
        employeeService.deleteEmployee(id);
        return ResponseEntity.ok(new ApiResponse<>("Employee deleted successfully", null));
    }
    
    // Upload Resume
    @PostMapping(value = "/{id}/resume", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> uploadResume(@PathVariable Long id, @RequestParam("file") MultipartFile file) throws IOException {
        employeeService.uploadResume(id, file);
        return ResponseEntity.ok(new ApiResponse<>("Resume uploaded successfully", null));
    }

    // Download Resume
    @GetMapping(value = "/{id}/resume", produces = MediaType.APPLICATION_PDF_VALUE)
    public ResponseEntity<byte[]> getResume(@PathVariable Long id) throws IOException {
        byte[] data = employeeService.getResumeData(id);
        if (data == null) {
             return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(data);
    }

    // Upload Profile Picture
    @PostMapping(value = "/{id}/profile-picture", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> uploadProfilePicture(@PathVariable Long id, @RequestParam("file") MultipartFile file) throws IOException {
        employeeService.uploadProfilePicture(id, file);
        return ResponseEntity.ok(new ApiResponse<>("Profile picture uploaded successfully", null));
    }

    // Get Profile Picture
    @GetMapping(value = "/{id}/profile-picture", produces = {MediaType.IMAGE_JPEG_VALUE, MediaType.IMAGE_PNG_VALUE})
    public ResponseEntity<byte[]> getProfilePicture(@PathVariable Long id) throws IOException {
        byte[] image = employeeService.getProfilePicture(id);
        if (image == null) {
             return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(image);
    }

    private EmployeeResponse mapToResponse(Employee employee) {
        EmployeeResponse dto = new EmployeeResponse();
        dto.setId(employee.getId());
        dto.setUsername(employee.getUsername());
        dto.setEmail(employee.getEmail());
        dto.setFirstName(employee.getFirstName());
        dto.setLastName(employee.getLastName());
        dto.setPhone(employee.getPhone());
        dto.setPosition(employee.getPosition());
        dto.setHireDate(employee.getHireDate());
        dto.setSalary(employee.getSalary());
        dto.setRole(employee.getRole());
        dto.setActive(employee.isActive());

        if (employee.getDepartment() != null) {
            dto.setDepartmentId(employee.getDepartment().getId());
            dto.setDepartmentName(employee.getDepartment().getName());
        }
        if (employee.getTeam() != null) {
            dto.setTeamId(employee.getTeam().getId());
            dto.setTeamName(employee.getTeam().getName());
        }
        return dto;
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

    // DTO for creating/updating an employee
    public static class EmployeeRequest {
        private String username;
        @Size(min = 8, message = "Password must be at least 8 characters long")
        @Pattern(regexp = "^(?=.*[A-Z])(?=.*\\d)(?=.*[\\W_]).{8,}$", 
                 message = "Password must contain at least one uppercase letter, one number, and one special character")
        private String password;
        private String email;
        private String firstName;
        private String lastName;
        private String phone;
        private String position;
        private LocalDate hireDate;
        private Double salary;
        private Long departmentId;
        private Long teamId;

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
        public String getPhone() { return phone; }
        public void setPhone(String phone) { this.phone = phone; }
        public String getPosition() { return position; }
        public void setPosition(String position) { this.position = position; }
        public LocalDate getHireDate() { return hireDate; }
        public void setHireDate(LocalDate hireDate) { this.hireDate = hireDate; }
        public Double getSalary() { return salary; }
        public void setSalary(Double salary) { this.salary = salary; }
        public Long getDepartmentId() { return departmentId; }
        public void setDepartmentId(Long departmentId) { this.departmentId = departmentId; }
        public Long getTeamId() { return teamId; }
        public void setTeamId(Long teamId) { this.teamId = teamId; }
    }

    public static class EmployeeResponse {
        private Long id;
        private String username;
        private String email;
        private String firstName;
        private String lastName;
        private String phone;
        private String position;
        private LocalDate hireDate;
        private Double salary;
        private String role;
        private boolean isActive;
        private Long departmentId;
        private String departmentName;
        private Long teamId;
        private String teamName;

        public Long getId() { return id; }
        public void setId(Long id) { this.id = id; }
        public String getUsername() { return username; }
        public void setUsername(String username) { this.username = username; }
        public String getEmail() { return email; }
        public void setEmail(String email) { this.email = email; }
        public String getFirstName() { return firstName; }
        public void setFirstName(String firstName) { this.firstName = firstName; }
        public String getLastName() { return lastName; }
        public void setLastName(String lastName) { this.lastName = lastName; }
        public String getPhone() { return phone; }
        public void setPhone(String phone) { this.phone = phone; }
        public String getPosition() { return position; }
        public void setPosition(String position) { this.position = position; }
        public LocalDate getHireDate() { return hireDate; }
        public void setHireDate(LocalDate hireDate) { this.hireDate = hireDate; }
        public Double getSalary() { return salary; }
        public void setSalary(Double salary) { this.salary = salary; }
        public String getRole() { return role; }
        public void setRole(String role) { this.role = role; }
        public boolean isActive() { return isActive; }
        public void setActive(boolean active) { isActive = active; }
        public Long getDepartmentId() { return departmentId; }
        public void setDepartmentId(Long departmentId) { this.departmentId = departmentId; }
        public String getDepartmentName() { return departmentName; }
        public void setDepartmentName(String departmentName) { this.departmentName = departmentName; }
        public Long getTeamId() { return teamId; }
        public void setTeamId(Long teamId) { this.teamId = teamId; }
        public String getTeamName() { return teamName; }
        public void setTeamName(String teamName) { this.teamName = teamName; }
    }
}
