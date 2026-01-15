package com.hrm.service;

import com.hrm.controller.TaskController.TaskRequest;
import com.hrm.entity.Employee;
import com.hrm.entity.Project;
import com.hrm.entity.Task;
import com.hrm.repository.EmployeeRepository;
import com.hrm.repository.ProjectRepository;
import com.hrm.repository.TaskRepository;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class TaskService {

    private final TaskRepository taskRepository;
    private final ProjectRepository projectRepository;
    private final EmployeeRepository employeeRepository;

    public TaskService(TaskRepository taskRepository, ProjectRepository projectRepository, EmployeeRepository employeeRepository) {
        this.taskRepository = taskRepository;
        this.projectRepository = projectRepository;
        this.employeeRepository = employeeRepository;
    }

    public List<Task> getAllTasks() {
        return taskRepository.findAll();
    }

    public Task getTaskById(Long id) {
        return taskRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Task not found with id: " + id));
    }

    public List<Task> getTasksByEmployeeId(Long employeeId) {
        return taskRepository.findByAssignedToId(employeeId);
    }

    public List<Task> getTasksByProjectId(Long projectId) {
        return taskRepository.findByProjectId(projectId);
    }

    public Task createTask(TaskRequest request) {
        Task task = new Task();
        task.setTitle(request.getTitle());
        task.setDescription(request.getDescription());
        task.setDueDate(request.getDueDate());
        task.setStatus(request.getStatus() != null ? request.getStatus() : Task.TaskStatus.TODO);

        // Project is optional
        if (request.getProjectId() != null) {
            Project project = projectRepository.findById(request.getProjectId())
                    .orElseThrow(() -> new RuntimeException("Project not found with id: " + request.getProjectId()));
            task.setProject(project);
        }

        // Assigned employee is optional
        if (request.getAssignedToId() != null) {
            Employee assignedTo = employeeRepository.findById(request.getAssignedToId())
                    .orElseThrow(() -> new RuntimeException("Employee not found with id: " + request.getAssignedToId()));
            task.setAssignedTo(assignedTo);
        }

        return taskRepository.save(task);
    }

    public Task updateTask(Long id, TaskRequest request) {
        Task existingTask = getTaskById(id);

        existingTask.setTitle(request.getTitle());
        existingTask.setDescription(request.getDescription());
        existingTask.setDueDate(request.getDueDate());
        if (request.getStatus() != null) {
            existingTask.setStatus(request.getStatus());
        }

        // Project is optional
        if (request.getProjectId() != null) {
            Project project = projectRepository.findById(request.getProjectId())
                    .orElseThrow(() -> new RuntimeException("Project not found with id: " + request.getProjectId()));
            existingTask.setProject(project);
        }

        // Assigned employee is optional
        if (request.getAssignedToId() != null) {
            Employee assignedTo = employeeRepository.findById(request.getAssignedToId())
                    .orElseThrow(() -> new RuntimeException("Employee not found with id: " + request.getAssignedToId()));
            existingTask.setAssignedTo(assignedTo);
        }

        return taskRepository.save(existingTask);
    }

    public void deleteTask(Long id) {
        if (!taskRepository.existsById(id)) {
            throw new RuntimeException("Task not found with id: " + id);
        }
        taskRepository.deleteById(id);
    }

    public Task updateTaskStatusForEmployee(Long employeeId, Long taskId, Task.TaskStatus status) {
        Employee employee = employeeRepository.findById(employeeId)
                .orElseThrow(() -> new RuntimeException("Employee not found with id: " + employeeId));

        Task task = getTaskById(taskId);

        if (!task.getAssignedTo().getId().equals(employeeId)) {
            throw new RuntimeException("Task is not assigned to this employee");
        }

        task.setStatus(status);
        return taskRepository.save(task);
    }
}