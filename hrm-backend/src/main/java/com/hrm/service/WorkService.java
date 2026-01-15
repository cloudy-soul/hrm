package com.hrm.service;

import com.hrm.entity.*;
import com.hrm.repository.*;
import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class WorkService {
    private final EmployeeRepository employeeRepository;
    private final DepartmentRepository departmentRepository;
    private final TeamRepository teamRepository;
    private final ProjectRepository projectRepository;
    private final TaskRepository taskRepository;

    public WorkService(EmployeeRepository employeeRepository, DepartmentRepository departmentRepository,
                       TeamRepository teamRepository, ProjectRepository projectRepository,
                       TaskRepository taskRepository) {
        this.employeeRepository = employeeRepository;
        this.departmentRepository = departmentRepository;
        this.teamRepository = teamRepository;
        this.projectRepository = projectRepository;
        this.taskRepository = taskRepository;
    }

    public List<Employee> getAllEmployees() { return employeeRepository.findAll(); }
    public List<Employee> searchEmployees(String query) { return employeeRepository.searchEmployees(query); }
    
    public List<Department> getAllDepartments() { return departmentRepository.findAll(); }
    public Department createDepartment(Department department) { return departmentRepository.save(department); }

    public List<Team> getAllTeams() { return teamRepository.findAll(); }
    public Team createTeam(Team team) { return teamRepository.save(team); }

    public List<Project> getAllProjects() { return projectRepository.findAll(); }
    public Project createProject(Project project) { return projectRepository.save(project); }

    public List<Task> getAllTasks() { return taskRepository.findAll(); }
    public Task createTask(Task task) { return taskRepository.save(task); }
}