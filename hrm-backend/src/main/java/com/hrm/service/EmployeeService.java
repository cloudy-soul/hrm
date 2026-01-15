package com.hrm.service;

import com.hrm.controller.EmployeeController.EmployeeRequest;
import com.hrm.entity.Employee;
import com.hrm.entity.Department;
import com.hrm.entity.Team;
import com.hrm.repository.EmployeeRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.security.crypto.password.PasswordEncoder;
import java.util.List;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.UUID;

import com.hrm.repository.DepartmentRepository;
import com.hrm.repository.TeamRepository;
import com.hrm.repository.AccessAccountRepository;
@Service
public class EmployeeService {
    
    private final EmployeeRepository employeeRepository;
    private final DepartmentRepository departmentRepository;
    private final TeamRepository teamRepository;
    private final PasswordEncoder passwordEncoder;
    private final AccessAccountRepository accessAccountRepository;
    
    private final Path fileStorageLocation = Paths.get("uploads").toAbsolutePath().normalize();

    public EmployeeService(EmployeeRepository employeeRepository, DepartmentRepository departmentRepository, TeamRepository teamRepository, PasswordEncoder passwordEncoder, AccessAccountRepository accessAccountRepository) {
        this.employeeRepository = employeeRepository;
        this.departmentRepository = departmentRepository;
        this.teamRepository = teamRepository;
        this.passwordEncoder = passwordEncoder;
        this.accessAccountRepository = accessAccountRepository;
        
        try {
            Files.createDirectories(this.fileStorageLocation);
        } catch (Exception ex) {
            throw new RuntimeException("Could not create the directory where the uploaded files will be stored.", ex);
        }
    }

    public List<Employee> getAllEmployees() {
        return employeeRepository.findAll();
    }
    
    public List<Employee> getEmployeesByDepartment(Long departmentId) {
        return employeeRepository.findByDepartmentId(departmentId);
    }
    
    public List<Employee> getEmployeesByTeam(Long teamId) {
        return employeeRepository.findByTeamId(teamId);
    }

    public Employee getEmployeeById(Long id) {
        return employeeRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Employee not found"));
    }

    public Employee getEmployeeByUsername(String username) {
        return employeeRepository.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("Employee not found with username: " + username));
    }

    public Employee updateEmployeeFromRequest(Long id, EmployeeRequest request) {
        Employee existing = getEmployeeById(id);
        if (request.getFirstName() != null) existing.setFirstName(request.getFirstName());
        if (request.getLastName() != null) existing.setLastName(request.getLastName());
        if (request.getPhone() != null) existing.setPhone(request.getPhone());
        if (request.getPosition() != null) existing.setPosition(request.getPosition());
        if (request.getHireDate() != null) existing.setHireDate(request.getHireDate());
        if (request.getSalary() != null) existing.setSalary(request.getSalary());

        // Validate and update email, ensuring it remains unique
        if (request.getEmail() != null && !request.getEmail().equalsIgnoreCase(existing.getEmail())) {
            accessAccountRepository.findByEmail(request.getEmail()).ifPresent(acc -> {
                throw new RuntimeException("Email is already in use by another account.");
            });
            existing.setEmail(request.getEmail());
        }

        Long departmentId = request.getDepartmentId();
        if (departmentId != null) {
            Department department = departmentRepository.findById(departmentId)
                    .orElseThrow(() -> new RuntimeException("Department not found"));
            existing.setDepartment(department);
        }

        Long teamId = request.getTeamId();
        if (teamId != null) {
            Team team = teamRepository.findById(teamId)
                    .orElseThrow(() -> new RuntimeException("Team not found"));
            existing.setTeam(team);
        }
        return employeeRepository.save(existing);
    }

    public void deleteEmployee(Long id) {
        if (!employeeRepository.existsById(id)) {
            throw new RuntimeException("Employee not found");
        }
        employeeRepository.deleteById(id);
    }

    public void uploadResume(Long id, MultipartFile file) throws java.io.IOException {
        Employee employee = getEmployeeById(id);
        String fileName = "resume_" + id + "_" + UUID.randomUUID() + "_" + file.getOriginalFilename();
        Path targetLocation = this.fileStorageLocation.resolve(fileName);
        Files.copy(file.getInputStream(), targetLocation, StandardCopyOption.REPLACE_EXISTING);
        
        employee.setResumePath(fileName);
        employeeRepository.save(employee);
    }
    
    public byte[] getResumeData(Long id) throws java.io.IOException {
        Employee employee = getEmployeeById(id);
        if (employee.getResumePath() == null) return null;
        Path filePath = this.fileStorageLocation.resolve(employee.getResumePath()).normalize();
        return Files.readAllBytes(filePath);
    }

    public void uploadProfilePicture(Long id, MultipartFile file) throws java.io.IOException {
        Employee employee = getEmployeeById(id);
        String fileName = "pfp_" + id + "_" + UUID.randomUUID() + "_" + file.getOriginalFilename();
        Path targetLocation = this.fileStorageLocation.resolve(fileName);
        Files.copy(file.getInputStream(), targetLocation, StandardCopyOption.REPLACE_EXISTING);
        
        employee.setProfilePicturePath(fileName);
        employeeRepository.save(employee);
    }

    public byte[] getProfilePicture(Long id) throws java.io.IOException {
        Employee employee = getEmployeeById(id);
        if (employee.getProfilePicturePath() == null) return null;
        Path filePath = this.fileStorageLocation.resolve(employee.getProfilePicturePath()).normalize();
        return Files.readAllBytes(filePath);
    }
}