package com.hrm.service;

import com.hrm.entity.AccessAccount;
import com.hrm.entity.Admin;
import com.hrm.entity.Employee;
import com.hrm.entity.EmployeeProjectAccess;
import com.hrm.entity.Project;
import com.hrm.repository.AccessAccountRepository;
import com.hrm.repository.EmployeeProjectAccessRepository;
import com.hrm.repository.EmployeeRepository;
import com.hrm.repository.ProjectRepository;
import com.hrm.repository.TaskRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;

@Service
public class ProjectAccessService {

    private final EmployeeProjectAccessRepository accessRepository;
    private final EmployeeRepository employeeRepository;
    private final ProjectRepository projectRepository;
    private final AccessAccountRepository accessAccountRepository;
    private final TaskRepository taskRepository;

    public ProjectAccessService(EmployeeProjectAccessRepository accessRepository,
                               EmployeeRepository employeeRepository,
                               ProjectRepository projectRepository,
                               AccessAccountRepository accessAccountRepository,
                               TaskRepository taskRepository) {
        this.accessRepository = accessRepository;
        this.employeeRepository = employeeRepository;
        this.projectRepository = projectRepository;
        this.accessAccountRepository = accessAccountRepository;
        this.taskRepository = taskRepository;
    }

    /**
     * Grant or update access level for an employee to a project
     */
    @Transactional
    public EmployeeProjectAccess grantAccess(Long employeeId, Long projectId,
                                            EmployeeProjectAccess.AccessLevel accessLevel,
                                            Long adminId) {
        Employee employee = employeeRepository.findById(employeeId)
                .orElseThrow(() -> new RuntimeException("Employee not found with id: " + employeeId));

        Project project = projectRepository.findById(projectId)
                .orElseThrow(() -> new RuntimeException("Project not found with id: " + projectId));

        AccessAccount account = accessAccountRepository.findById(adminId)
                .orElseThrow(() -> new RuntimeException("Admin not found with id: " + adminId));

        if (!(account instanceof Admin)) {
            throw new RuntimeException("Account with id " + adminId + " is not an admin");
        }

        Admin admin = (Admin) account;

        Optional<EmployeeProjectAccess> existingAccess =
                accessRepository.findByEmployeeIdAndProjectId(employeeId, projectId);

        EmployeeProjectAccess access;
        if (existingAccess.isPresent()) {
            access = existingAccess.get();
            access.setAccessLevel(accessLevel);
            access.setGrantedBy(admin);
        } else {
            access = new EmployeeProjectAccess();
            access.setEmployee(employee);
            access.setProject(project);
            access.setAccessLevel(accessLevel);
            access.setGrantedBy(admin);
        }

        return accessRepository.save(access);
    }

    /**
     * Revoke access for an employee to a project
     */
    @Transactional
    public void revokeAccess(Long employeeId, Long projectId) {
        accessRepository.deleteByEmployeeIdAndProjectId(employeeId, projectId);
    }

    /**
     * Get access level for an employee on a project
     * Returns READ if employee has tasks on the project (default access)
     * Otherwise returns explicitly granted access level or NO_ACCESS
     */
    public EmployeeProjectAccess.AccessLevel getAccessLevel(Long employeeId, Long projectId) {
        // Check if employee has tasks on this project (automatic READ access)
        boolean hasTasks = taskRepository.existsByAssignedToIdAndProjectId(employeeId, projectId);
        if (hasTasks) {
            return EmployeeProjectAccess.AccessLevel.READ;
        }

        // Check for explicitly granted access
        Optional<EmployeeProjectAccess> access =
                accessRepository.findByEmployeeIdAndProjectId(employeeId, projectId);

        return access.map(EmployeeProjectAccess::getAccessLevel)
                     .orElse(EmployeeProjectAccess.AccessLevel.NO_ACCESS);
    }

    /**
     * Check if employee has read access (READ or WRITE)
     */
    public boolean hasReadAccess(Long employeeId, Long projectId) {
        EmployeeProjectAccess.AccessLevel level = getAccessLevel(employeeId, projectId);
        return level == EmployeeProjectAccess.AccessLevel.READ ||
               level == EmployeeProjectAccess.AccessLevel.WRITE;
    }

    /**
     * Check if employee has write access
     */
    public boolean hasWriteAccess(Long employeeId, Long projectId) {
        EmployeeProjectAccess.AccessLevel level = getAccessLevel(employeeId, projectId);
        return level == EmployeeProjectAccess.AccessLevel.WRITE;
    }

    /**
     * Get all projects accessible to an employee (with any access level except NO_ACCESS)
     */
    public List<Project> getAccessibleProjects(Long employeeId) {
        List<Project> accessibleProjects = new ArrayList<>();

        // Get projects where employee has explicit access
        List<EmployeeProjectAccess> explicitAccess = accessRepository.findByEmployeeId(employeeId);
        for (EmployeeProjectAccess access : explicitAccess) {
            if (access.getAccessLevel() != EmployeeProjectAccess.AccessLevel.NO_ACCESS) {
                accessibleProjects.add(access.getProject());
            }
        }

        // Get projects where employee has tasks (automatic READ access)
        // This would require getting all tasks for the employee and extracting unique projects
        // For simplicity, we can use the existing method from ProjectRepository
        List<Project> projectsWithTasks = projectRepository.findProjectsByEmployeeId(employeeId);

        // Add projects with tasks if not already in the list
        for (Project project : projectsWithTasks) {
            if (accessibleProjects.stream().noneMatch(p -> p.getId().equals(project.getId()))) {
                accessibleProjects.add(project);
            }
        }

        return accessibleProjects;
    }

    /**
     * Get all access records for a project
     */
    public List<EmployeeProjectAccess> getProjectAccessList(Long projectId) {
        return accessRepository.findByProjectId(projectId);
    }

    /**
     * Get all access records for an employee
     */
    public List<EmployeeProjectAccess> getEmployeeAccessList(Long employeeId) {
        return accessRepository.findByEmployeeId(employeeId);
    }

    /**
     * Get access record for a specific employee-project combination
     */
    public Optional<EmployeeProjectAccess> getAccessRecord(Long employeeId, Long projectId) {
        return accessRepository.findByEmployeeIdAndProjectId(employeeId, projectId);
    }
}
