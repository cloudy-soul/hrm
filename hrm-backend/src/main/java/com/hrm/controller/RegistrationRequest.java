package com.hrm.controller;
import com.fasterxml.jackson.annotation.JsonTypeInfo;
import com.fasterxml.jackson.annotation.JsonSubTypes;
import com.hrm.entity.AccessAccount;
import com.hrm.entity.Admin;
import com.hrm.entity.Employee;

public class RegistrationRequest {

    @JsonTypeInfo(
            use = JsonTypeInfo.Id.NAME,
            include = JsonTypeInfo.As.PROPERTY,
            property = "role",
            visible = true,
            defaultImpl = Employee.class
    )
    @JsonSubTypes({
            @JsonSubTypes.Type(value = Employee.class, name = "EMPLOYEE"),
            @JsonSubTypes.Type(value = Admin.class, name = "ADMIN")
    })
    private AccessAccount account;

    private Long departmentId;
    private Long teamId;

    public AccessAccount getAccount() { return account; }
    public void setAccount(AccessAccount account) { this.account = account; }
    public Long getDepartmentId() { return departmentId; }
    public void setDepartmentId(Long departmentId) { this.departmentId = departmentId; }
    public Long getTeamId() { return teamId; }
    public void setTeamId(Long teamId) { this.teamId = teamId; }
}