package com.hrm.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.Data;
import lombok.ToString;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "teams")
@Data
public class Team {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private String name;
    
    private String description;
    
    @ManyToOne
    @JoinColumn(name = "department_id")
    @JsonIgnore // Prevents infinite loop during JSON serialization
    private Department department;
    
    @OneToMany(mappedBy = "team")
    @JsonIgnore
    @ToString.Exclude
    private List<Employee> members = new ArrayList<>();
    
    @OneToMany(mappedBy = "team")
    @JsonIgnore
    @ToString.Exclude
    private List<Project> projects;
}
