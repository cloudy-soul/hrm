package com.hrm.service;

import com.hrm.controller.CalendarEventDto;
import com.hrm.entity.LeaveRequest;
import com.hrm.entity.Task;
import com.hrm.repository.LeaveRequestRepository;
import com.hrm.repository.TaskRepository;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

@Service
public class CalendarService {

    private final TaskRepository taskRepository;
    private final LeaveRequestRepository leaveRequestRepository;

    public CalendarService(TaskRepository taskRepository, LeaveRequestRepository leaveRequestRepository) {
        this.taskRepository = taskRepository;
        this.leaveRequestRepository = leaveRequestRepository;
    }

    public List<CalendarEventDto> getCalendarEvents(Long employeeId) {
        List<CalendarEventDto> events = new ArrayList<>();

        // Fetch Tasks
        List<Task> tasks = taskRepository.findByAssignedToId(employeeId);
        for (Task task : tasks) {
            if (task.getDueDate() != null) {
                CalendarEventDto dto = new CalendarEventDto();
                dto.setId(task.getId());
                dto.setTitle("Task: " + task.getTitle());
                dto.setStart(task.getDueDate());
                dto.setEnd(task.getDueDate());
                dto.setType("TASK");
                dto.setStatus(task.getStatus().name());
                dto.setDescription(task.getDescription());
                events.add(dto);
            }
        }

        // Fetch Leave Requests
        List<LeaveRequest> leaves = leaveRequestRepository.findByEmployeeId(employeeId);
        for (LeaveRequest leave : leaves) {
            CalendarEventDto dto = new CalendarEventDto();
            dto.setId(leave.getId());
            dto.setTitle("Leave: " + leave.getLeaveType());
            dto.setStart(leave.getStartDate());
            dto.setEnd(leave.getEndDate());
            dto.setType("LEAVE");
            dto.setStatus(leave.getStatus().name());
            dto.setDescription(leave.getReason());
            events.add(dto);
        }

        return events;
    }
}