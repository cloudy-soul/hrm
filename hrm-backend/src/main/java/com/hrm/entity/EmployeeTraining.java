package com.hrm.entity;

import jakarta.persistence.*;
import lombok.Data;
import java.time.LocalDate;

@Entity
@Data
@Table(name = "employee_trainings")
public class EmployeeTraining {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String skillName; // Maps to 'title' in the request/response

    private String description;

    private String duration;

    @Enumerated(EnumType.STRING)
    private TrainingStatus status;

    private LocalDate startDate;

    private LocalDate completionDate;

    @ManyToOne
    @JoinColumn(name = "employee_id")
    private Employee employee;

    public enum TrainingStatus {
        PENDING, IN_PROGRESS, COMPLETED
    }
}