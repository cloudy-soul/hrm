package com.hrm.service;

import com.hrm.entity.Employee;
import com.hrm.entity.Team;
import com.hrm.entity.Department;
import com.hrm.repository.DepartmentRepository;
import com.hrm.repository.EmployeeRepository;
import com.hrm.repository.TeamRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;

@Service
public class TeamService {

    private final TeamRepository teamRepository;
    private final EmployeeRepository employeeRepository;
    private final DepartmentRepository departmentRepository;

    public TeamService(TeamRepository teamRepository, EmployeeRepository employeeRepository, DepartmentRepository departmentRepository) {
        this.teamRepository = teamRepository;
        this.employeeRepository = employeeRepository;
        this.departmentRepository = departmentRepository;
    }

    @Transactional(readOnly = true)
    public List<Team> getAllTeams() {
        return teamRepository.findAllWithMembers();
    }

    @Transactional
    public Team createTeam(String name, String description, Long departmentId, List<Long> memberIds) {
        Team team = new Team();
        team.setName(name);
        team.setDescription(description);

        if (departmentId != null) {
            Department department = departmentRepository.findById(departmentId)
                    .orElseThrow(() -> new RuntimeException("Department not found"));
            team.setDepartment(department);
        }

        Team savedTeam = teamRepository.save(team);

        if (memberIds != null && !memberIds.isEmpty()) {
            List<Employee> employees = employeeRepository.findAllById(memberIds);
            employees.forEach(emp -> emp.setTeam(savedTeam));
            employeeRepository.saveAll(employees);
            savedTeam.setMembers(employees);
        }
        return savedTeam;
    }

    @Transactional
    public Team addMemberToTeam(Long teamId, Long employeeId) {
        Team team = teamRepository.findById(teamId)
                .orElseThrow(() -> new RuntimeException("Team not found"));
        Employee employee = employeeRepository.findById(employeeId)
                .orElseThrow(() -> new RuntimeException("Employee not found"));

        employee.setTeam(team);
        employeeRepository.save(employee);
        team.getMembers().add(employee);
        return team;
    }

    @Transactional
    public Team removeMemberFromTeam(Long teamId, Long employeeId) {
        Team team = teamRepository.findById(teamId)
                .orElseThrow(() -> new RuntimeException("Team not found"));
        Employee employee = employeeRepository.findById(employeeId)
                .orElseThrow(() -> new RuntimeException("Employee not found"));

        employee.setTeam(null);
        employeeRepository.save(employee);
        team.getMembers().remove(employee);
        return team;
    }

    @Transactional
    public Team updateTeamDetails(Long teamId, String name, String description, Long departmentId) {
        Team team = teamRepository.findById(teamId)
                .orElseThrow(() -> new RuntimeException("Team not found"));

        if (name != null && !name.isEmpty()) team.setName(name);
        if (description != null) team.setDescription(description);

        if (departmentId != null) {
            Department department = departmentRepository.findById(departmentId)
                    .orElseThrow(() -> new RuntimeException("Department not found"));
            team.setDepartment(department);
        }
        return teamRepository.save(team);
    }
}