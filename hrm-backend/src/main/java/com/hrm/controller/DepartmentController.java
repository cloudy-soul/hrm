package com.hrm.controller;


import com.hrm.entity.Department;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import com.hrm.service.*;
import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/departments")
public class DepartmentController {

    private final DepartmentService departmentService;

    public DepartmentController(DepartmentService departmentService) {
        this.departmentService = departmentService;
    }

    @PostMapping
    public ResponseEntity<?> createDepartment(@RequestBody DepartmentRequest request) {
        try {
            Department newDepartment = departmentService.createDepartment(request.getName(), request.getDescription(), request.getManagerId());
            return ResponseEntity.status(HttpStatus.CREATED).body(new ApiResponse<>("Department created successfully", newDepartment));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(new ErrorResponse(e.getMessage()));
        }
    }

    @GetMapping
    public ResponseEntity<List<DepartmentResponse>> getAllDepartments() {
        List<Department> departments = departmentService.getAllDepartments();
        List<DepartmentResponse> response = departments.stream().map(dept -> {
            DepartmentResponse dto = new DepartmentResponse();
            dto.setId(dept.getId());
            dto.setName(dept.getName());
            dto.setDescription(dept.getDescription());
            if (dept.getManager() != null) {
                dto.setManagerId(dept.getManager().getId());
                dto.setManagerName(dept.getManager().getFirstName() + " " + dept.getManager().getLastName());
            }
            return dto;
        }).collect(Collectors.toList());
        return ResponseEntity.ok(response);
    }

    @PutMapping("/{departmentId}/manager/{employeeId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> assignManager(@PathVariable Long departmentId, @PathVariable Long employeeId) {
        try {
            Department updatedDepartment = departmentService.assignManagerToDepartment(departmentId, employeeId);
            return ResponseEntity.ok(new ApiResponse<>("Manager assigned to department successfully", updatedDepartment));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(new ErrorResponse(e.getMessage()));
        }
    }

    public static class DepartmentRequest {
        private String name;
        private String description;
        private Long managerId;

        public String getName() { return name; }
        public void setName(String name) { this.name = name; }
        public String getDescription() { return description; }
        public void setDescription(String description) { this.description = description; }
        public Long getManagerId() { return managerId; }
        public void setManagerId(Long managerId) { this.managerId = managerId; }
    }

    public static class DepartmentResponse {
        private Long id;
        private String name;
        private String description;
        private Long managerId;
        private String managerName;

        public Long getId() { return id; }
        public void setId(Long id) { this.id = id; }
        public String getName() { return name; }
        public void setName(String name) { this.name = name; }
        public String getDescription() { return description; }
        public void setDescription(String description) { this.description = description; }
        public Long getManagerId() { return managerId; }
        public void setManagerId(Long managerId) { this.managerId = managerId; }
        public String getManagerName() { return managerName; }
        public void setManagerName(String managerName) { this.managerName = managerName; }
    }
}