package com.hrm.service;

import com.hrm.entity.AccessAccount;
import com.hrm.entity.Department;
import com.hrm.repository.AccessAccountRepository;
import com.hrm.repository.DepartmentRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class DepartmentService {

    private final DepartmentRepository departmentRepository;
    private final AccessAccountRepository accessAccountRepository;

    public DepartmentService(DepartmentRepository departmentRepository, AccessAccountRepository accessAccountRepository) {
        this.departmentRepository = departmentRepository;
        this.accessAccountRepository = accessAccountRepository;
    }

    public Department createDepartment(String name, String description, Long managerId) {
        Department department = new Department();
        department.setName(name);
        department.setDescription(description);
        if (managerId != null) {
            AccessAccount manager = accessAccountRepository.findById(managerId)
                    .orElseThrow(() -> new RuntimeException("Manager not found with id: " + managerId));
            department.setManager(manager);
        }
        return departmentRepository.save(department);
    }

    public List<Department> getAllDepartments() {
        return departmentRepository.findAll();
    }

    @Transactional
    public Department assignManagerToDepartment(Long departmentId, Long employeeId) {
        Department department = departmentRepository.findById(departmentId)
                .orElseThrow(() -> new RuntimeException("Department not found with id: " + departmentId));

        AccessAccount manager = accessAccountRepository.findById(employeeId)
                .orElseThrow(() -> new RuntimeException("User (to be manager) not found with id: " + employeeId));

        department.setManager(manager);
        return departmentRepository.save(department);
    }
}