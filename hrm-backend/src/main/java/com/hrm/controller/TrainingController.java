package com.hrm.controller;

import com.hrm.entity.EmployeeTraining;
import com.hrm.service.TrainingService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.time.LocalDate;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/training")
public class TrainingController {

    private final TrainingService trainingService;

    public TrainingController(TrainingService trainingService) {
        this.trainingService = trainingService;
    }

    // Assign training (Admin only)
    @PostMapping("/employee/{employeeId}/assign")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<?> assignTraining(@PathVariable Long employeeId, @RequestBody TrainingRequest request) {
        if (request.getTitle() == null || request.getTitle().isEmpty()) {
            return ResponseEntity.badRequest().body(new ErrorResponse("Training title is required"));
        }
        EmployeeTraining training = trainingService.assignTraining(employeeId, request.getTitle(), request.getDescription(), request.getDuration());
        return ResponseEntity.ok(new ApiResponse<>("Training assigned: " + request.getTitle(), mapToResponse(training)));
    }

    // Get all trainings for an employee
    @GetMapping("/employee/{employeeId}")
    @PreAuthorize("hasAnyRole('ADMIN', 'EMPLOYEE')")
    public ResponseEntity<?> getEmployeeTrainings(@PathVariable Long employeeId) {
        List<EmployeeTraining> trainings = trainingService.getEmployeeTrainings(employeeId);
        List<TrainingResponse> response = trainings.stream().map(this::mapToResponse).collect(Collectors.toList());
        return ResponseEntity.ok(new ApiResponse<>("Trainings retrieved successfully", response));
    }

    // Start training
    @PutMapping("/{trainingId}/start")
    @PreAuthorize("hasAnyRole('ADMIN', 'EMPLOYEE')")
    public ResponseEntity<?> startTraining(@PathVariable Long trainingId) {
        try {
            EmployeeTraining training = trainingService.startTraining(trainingId);
            return ResponseEntity.ok(new ApiResponse<>("Training started", mapToResponse(training)));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new ErrorResponse(e.getMessage()));
        }
    }

    // Finish training
    @PutMapping("/{trainingId}/finish")
    @PreAuthorize("hasAnyRole('ADMIN', 'EMPLOYEE')")
    public ResponseEntity<?> finishTraining(@PathVariable Long trainingId) {
        try {
            EmployeeTraining training = trainingService.finishTraining(trainingId);
            return ResponseEntity.ok(new ApiResponse<>("Training finished. Skill added to profile.", mapToResponse(training)));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new ErrorResponse(e.getMessage()));
        }
    }

    private TrainingResponse mapToResponse(EmployeeTraining training) {
        TrainingResponse dto = new TrainingResponse();
        dto.setId(training.getId());
        dto.setTitle(training.getSkillName());
        dto.setDescription(training.getDescription());
        dto.setDuration(training.getDuration());
        dto.setStatus(training.getStatus());
        dto.setStartDate(training.getStartDate());
        dto.setCompletionDate(training.getCompletionDate());
        if (training.getEmployee() != null) {
            dto.setEmployeeId(training.getEmployee().getId());
            dto.setEmployeeName(training.getEmployee().getFirstName() + " " + training.getEmployee().getLastName());
        }
        return dto;
    }

    public static class TrainingRequest {
        private String title;
        private String description;
        private String duration;

        public String getTitle() { return title; }
        public void setTitle(String title) { this.title = title; }
        public String getDescription() { return description; }
        public void setDescription(String description) { this.description = description; }
        public String getDuration() { return duration; }
        public void setDuration(String duration) { this.duration = duration; }
    }

    public static class TrainingResponse {
        private Long id;
        private String title;
        private String description;
        private String duration;
        private EmployeeTraining.TrainingStatus status;
        private LocalDate startDate;
        private LocalDate completionDate;
        private Long employeeId;
        private String employeeName;

        public Long getId() { return id; }
        public void setId(Long id) { this.id = id; }
        public String getTitle() { return title; }
        public void setTitle(String title) { this.title = title; }
        public String getDescription() { return description; }
        public void setDescription(String description) { this.description = description; }
        public String getDuration() { return duration; }
        public void setDuration(String duration) { this.duration = duration; }
        public EmployeeTraining.TrainingStatus getStatus() { return status; }
        public void setStatus(EmployeeTraining.TrainingStatus status) { this.status = status; }
        public LocalDate getStartDate() { return startDate; }
        public void setStartDate(LocalDate startDate) { this.startDate = startDate; }
        public LocalDate getCompletionDate() { return completionDate; }
        public void setCompletionDate(LocalDate completionDate) { this.completionDate = completionDate; }
        public Long getEmployeeId() { return employeeId; }
        public void setEmployeeId(Long employeeId) { this.employeeId = employeeId; }
        public String getEmployeeName() { return employeeName; }
        public void setEmployeeName(String employeeName) { this.employeeName = employeeName; }
    }
}