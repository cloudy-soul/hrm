package com.hrm.entity;

import jakarta.persistence.*;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Entity
@Table(name = "admin")
@Data
@EqualsAndHashCode(callSuper = true)
@PrimaryKeyJoinColumn(name = "account_id")
public class Admin extends AccessAccount {
    @Column(name = "admin_level")
    private String adminLevel = "STANDARD";
}
