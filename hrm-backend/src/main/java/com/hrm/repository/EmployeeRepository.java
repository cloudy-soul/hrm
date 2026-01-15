package com.hrm.repository;

import com.hrm.entity.Employee;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;
import java.util.Optional;

public interface EmployeeRepository extends JpaRepository<Employee, Long> {
    @Query("SELECT e FROM Employee e WHERE e.firstName LIKE %:query% OR e.lastName LIKE %:query% OR e.email LIKE %:query%")
    List<Employee> searchEmployees(@Param("query") String query);

    List<Employee> findByDepartmentId(Long departmentId);
    List<Employee> findByTeamId(Long teamId);
    Optional<Employee> findByUsername(String username);
}