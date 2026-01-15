package com.hrm.service;

import com.hrm.controller.ProjectController.ProjectRequest;
import com.hrm.controller.ProjectController.TaskCreationDto;
import com.hrm.entity.Employee;
import com.hrm.entity.Project;
import com.hrm.entity.Task;
import com.hrm.entity.Team;
import com.hrm.repository.EmployeeRepository;
import com.hrm.repository.ProjectRepository;
import com.hrm.repository.TaskRepository;
import com.hrm.repository.TeamRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;

@Service
public class ProjectService {

    private final ProjectRepository projectRepository;
    private final TeamRepository teamRepository;
    private final TaskRepository taskRepository;
    private final EmployeeRepository employeeRepository;

    public ProjectService(ProjectRepository projectRepository, TeamRepository teamRepository, TaskRepository taskRepository, EmployeeRepository employeeRepository) {
        this.projectRepository = projectRepository;
        this.teamRepository = teamRepository;
        this.taskRepository = taskRepository;
        this.employeeRepository = employeeRepository;
    }

    @Transactional
    public Project createProject(ProjectRequest request) {
        Project project = new Project();
        project.setName(request.getName());
        project.setDescription(request.getDescription());
        project.setStartDate(request.getStartDate());
        project.setEndDate(request.getEndDate());
        project.setStatus(request.getStatus());

        // If a teamId is provided, associate the project with the team.
        // This change assumes the Project entity has a 'team' field and a `setTeam()` method,
        // which is necessary because the Team entity is missing the corresponding `setProject()` method.
        if (request.getTeamId() != null) {
            Team team = teamRepository.findById(request.getTeamId())
                    .orElseThrow(() -> new RuntimeException("Team not found with id: " + request.getTeamId()));
            project.setTeam(team);
        }

        Project savedProject = projectRepository.save(project);

        // Handle initial tasks assignment
        if (request.getInitialTasks() != null && !request.getInitialTasks().isEmpty()) {
            List<Task> createdTasks = new ArrayList<>();
            for (TaskCreationDto taskDto : request.getInitialTasks()) {
                Task task = new Task();
                task.setTitle(taskDto.getTitle());
                task.setDescription(taskDto.getDescription());
                task.setDueDate(taskDto.getDueDate());
                task.setStatus(Task.TaskStatus.TODO);
                task.setProject(savedProject);

                if (taskDto.getAssignedToId() != null) {
                    Employee assignedTo = employeeRepository.findById(taskDto.getAssignedToId())
                            .orElseThrow(() -> new RuntimeException("Employee not found with id: " + taskDto.getAssignedToId()));
                    task.setAssignedTo(assignedTo);
                }
                createdTasks.add(taskRepository.save(task));
            }
            savedProject.setTasks(createdTasks);
        }

        return savedProject;
    }

    public List<Project> getAllProjects() {
        return projectRepository.findAllWithTeam();
    }

    public Project getProjectById(Long id) {
        return projectRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Project not found with id: " + id));
    }

    public List<Project> getProjectsByEmployeeId(Long employeeId) {
        return projectRepository.findProjectsByEmployeeId(employeeId);
    }
}