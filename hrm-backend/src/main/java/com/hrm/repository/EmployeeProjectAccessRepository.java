package com.hrm.repository;

import com.hrm.entity.EmployeeProjectAccess;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;
import java.util.Optional;

public interface EmployeeProjectAccessRepository extends JpaRepository<EmployeeProjectAccess, Long> {

    // Find access level for a specific employee and project
    Optional<EmployeeProjectAccess> findByEmployeeIdAndProjectId(Long employeeId, Long projectId);

    // Find all access records for an employee
    List<EmployeeProjectAccess> findByEmployeeId(Long employeeId);

    // Find all access records for a project
    List<EmployeeProjectAccess> findByProjectId(Long projectId);

    // Delete access record for employee-project combination
    void deleteByEmployeeIdAndProjectId(Long employeeId, Long projectId);

    // Check if employee has specific access level or higher
    @Query("SELECT CASE WHEN COUNT(a) > 0 THEN true ELSE false END " +
           "FROM EmployeeProjectAccess a " +
           "WHERE a.employee.id = :employeeId " +
           "AND a.project.id = :projectId " +
           "AND a.accessLevel IN (:accessLevels)")
    boolean hasAccess(@Param("employeeId") Long employeeId,
                     @Param("projectId") Long projectId,
                     @Param("accessLevels") List<EmployeeProjectAccess.AccessLevel> accessLevels);
}
