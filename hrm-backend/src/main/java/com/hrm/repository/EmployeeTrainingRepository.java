package com.hrm.repository;

import com.hrm.entity.EmployeeTraining;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface EmployeeTrainingRepository extends JpaRepository<EmployeeTraining, Long> {
    List<EmployeeTraining> findByEmployeeId(Long employeeId);
}