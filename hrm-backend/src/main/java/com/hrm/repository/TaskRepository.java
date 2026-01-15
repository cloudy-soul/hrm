package com.hrm.repository;

import com.hrm.entity.Task;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface TaskRepository extends JpaRepository<Task, Long> {
    List<Task> findByAssignedToId(Long assignedToId);
    List<Task> findByProjectId(Long projectId);
    boolean existsByAssignedToIdAndProjectId(Long assignedToId, Long projectId);
}