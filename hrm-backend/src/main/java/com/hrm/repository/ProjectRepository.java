package com.hrm.repository;

import com.hrm.entity.Project;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;

public interface ProjectRepository extends JpaRepository<Project, Long> {
    @Query("SELECT p FROM Project p LEFT JOIN FETCH p.team")
    List<Project> findAllWithTeam();

    @Query("SELECT DISTINCT p FROM Project p JOIN p.tasks t WHERE t.assignedTo.id = :employeeId")
    List<Project> findProjectsByEmployeeId(@Param("employeeId") Long employeeId);
}