package com.hrm.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.Data;
import lombok.ToString;
import java.util.List;

@Entity
@Table(name = "departments")
@Data
public class Department {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private String name;
    
    private String description;
    
    @OneToOne
    @JoinColumn(name = "manager_id")
    @ToString.Exclude
    private AccessAccount manager;
    
    @OneToMany(mappedBy = "department")
    @JsonIgnore
    @ToString.Exclude
    private List<Employee> employees;
    
    @OneToMany(mappedBy = "department")
    @ToString.Exclude
    private List<Team> teams;
}
