package com.hrm.controller;

import com.hrm.entity.LeaveRequest;
import com.hrm.service.LeaveRequestService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/leave-requests")
@CrossOrigin("*")
public class LeaveRequestController {

    private final LeaveRequestService leaveRequestService;

    public LeaveRequestController(LeaveRequestService leaveRequestService) {
        this.leaveRequestService = leaveRequestService;
    }

    // Endpoint for an employee to submit a leave request
    @PostMapping("/employee/{employeeId}")
    public ResponseEntity<?> submitLeaveRequest(@PathVariable Long employeeId, @RequestBody LeaveRequestDto request) {
        try {
            LeaveRequest newRequest = leaveRequestService.createLeaveRequest(request, employeeId);
            return ResponseEntity.status(HttpStatus.CREATED).body(new ApiResponse<>("Leave request submitted successfully", newRequest));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new ErrorResponse(e.getMessage()));
        }
    }

    // Endpoint for an employee to view their own leave requests
    @GetMapping("/employee/{employeeId}")
    public ResponseEntity<?> getMyLeaveRequests(@PathVariable Long employeeId) {
        List<LeaveRequest> requests = leaveRequestService.getLeaveRequestsForEmployee(employeeId);
        return ResponseEntity.ok(requests);
    }

    // DTO for creating a leave request
    public static class LeaveRequestDto {
        private LeaveRequest.LeaveType leaveType;
        private LocalDate startDate;
        private LocalDate endDate;
        private String reason;

        // Getters and Setters
        public LeaveRequest.LeaveType getLeaveType() { return leaveType; }
        public void setLeaveType(LeaveRequest.LeaveType leaveType) { this.leaveType = leaveType; }
        public LocalDate getStartDate() { return startDate; }
        public void setStartDate(LocalDate startDate) { this.startDate = startDate; }
        public LocalDate getEndDate() { return endDate; }
        public void setEndDate(LocalDate endDate) { this.endDate = endDate; }
        public String getReason() { return reason; }
        public void setReason(String reason) { this.reason = reason; }
    }
}