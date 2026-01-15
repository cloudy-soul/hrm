package com.hrm.controller;

import com.hrm.service.TeamService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import com.hrm.entity.Team;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/teams")
public class TeamController {

    private final TeamService teamService;

    public TeamController(TeamService teamService) {
        this.teamService = teamService;
    }

    @PostMapping
    public ResponseEntity<?> createTeam(@RequestBody TeamRequest request) {
        try {
            Team newTeam = teamService.createTeam(request.getName(), request.getDescription(), request.getDepartmentId(), request.getMemberIds());
            return ResponseEntity.status(HttpStatus.CREATED).body(new ApiResponse<>("Team created successfully", mapToResponse(newTeam)));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(new ErrorResponse(e.getMessage()));
        }
    }

    @GetMapping
    public ResponseEntity<List<TeamResponse>> getAllTeams() {
        List<Team> teams = teamService.getAllTeams();
        List<TeamResponse> response = teams.stream().map(this::mapToResponse).collect(Collectors.toList());
        return ResponseEntity.ok(response);
    }

    @PutMapping("/{id}")
    public ResponseEntity<?> updateTeam(@PathVariable Long id, @RequestBody TeamRequest request) {
        try {
            Team updatedTeam = teamService.updateTeamDetails(id, request.getName(), request.getDescription(), request.getDepartmentId());
            return ResponseEntity.ok(new ApiResponse<>("Team updated successfully", mapToResponse(updatedTeam)));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new ErrorResponse(e.getMessage()));
        }
    }

    @PostMapping("/{teamId}/members/{employeeId}")
    public ResponseEntity<?> addMemberToTeam(@PathVariable Long teamId, @PathVariable Long employeeId) {
        try {
            Team updatedTeam = teamService.addMemberToTeam(teamId, employeeId);
            return ResponseEntity.ok(new ApiResponse<>("Member added to team successfully", mapToResponse(updatedTeam)));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new ErrorResponse(e.getMessage()));
        }
    }

    @DeleteMapping("/{teamId}/members/{employeeId}")
    public ResponseEntity<?> removeMemberFromTeam(@PathVariable Long teamId, @PathVariable Long employeeId) {
        try {
            Team updatedTeam = teamService.removeMemberFromTeam(teamId, employeeId);
            return ResponseEntity.ok(new ApiResponse<>("Member removed from team successfully", mapToResponse(updatedTeam)));
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(new ErrorResponse(e.getMessage()));
        }
    }

    private TeamResponse mapToResponse(Team team) {
        TeamResponse dto = new TeamResponse();
        dto.setId(team.getId());
        dto.setName(team.getName());
        dto.setDescription(team.getDescription());
        if (team.getDepartment() != null) {
            dto.setDepartmentId(team.getDepartment().getId());
            dto.setDepartmentName(team.getDepartment().getName());
        }
        List<TeamMemberDto> members = new ArrayList<>();
        if (team.getMembers() != null) {
            members = team.getMembers().stream().map(m -> {
                TeamMemberDto memberDto = new TeamMemberDto();
                memberDto.setId(m.getId());
                memberDto.setFirstName(m.getFirstName());
                memberDto.setLastName(m.getLastName());
                memberDto.setPosition(m.getPosition());
                String firstName = m.getFirstName() != null ? m.getFirstName() : "";
                String lastName = m.getLastName() != null ? m.getLastName() : "";
                String fullName = (firstName + " " + lastName).trim();
                if (fullName.isEmpty()) {
                    fullName = m.getUsername();
                }
                memberDto.setName(fullName);
                return memberDto;
            }).collect(Collectors.toList());
        }
        dto.setMembers(members);
        return dto;
    }

    public static class TeamResponse {
        private Long id;
        private String name;
        private String description;
        private Long departmentId;
        private String departmentName;
        private List<TeamMemberDto> members;

        public Long getId() { return id; }
        public void setId(Long id) { this.id = id; }
        public String getName() { return name; }
        public void setName(String name) { this.name = name; }
        public String getDescription() { return description; }
        public void setDescription(String description) { this.description = description; }
        public Long getDepartmentId() { return departmentId; }
        public void setDepartmentId(Long departmentId) { this.departmentId = departmentId; }
        public String getDepartmentName() { return departmentName; }
        public void setDepartmentName(String departmentName) { this.departmentName = departmentName; }
        public List<TeamMemberDto> getMembers() { return members; }
        public void setMembers(List<TeamMemberDto> members) { this.members = members; }
    }

    public static class TeamMemberDto {
        private Long id;
        private String name;
        private String firstName;
        private String lastName;
        private String position;

        public Long getId() { return id; }
        public void setId(Long id) { this.id = id; }
        public String getName() { return name; }
        public void setName(String name) { this.name = name; }
        public String getFirstName() { return firstName; }
        public void setFirstName(String firstName) { this.firstName = firstName; }
        public String getLastName() { return lastName; }
        public void setLastName(String lastName) { this.lastName = lastName; }
        public String getPosition() { return position; }
        public void setPosition(String position) { this.position = position; }
    }

    public static class TeamRequest {
        private String name;
        private String description;
        private Long departmentId;
        private List<Long> memberIds;

        public String getName() { return name; }
        public void setName(String name) { this.name = name; }
        public String getDescription() { return description; }
        public void setDescription(String description) { this.description = description; }
        public Long getDepartmentId() { return departmentId; }
        public void setDepartmentId(Long departmentId) { this.departmentId = departmentId; }
        public List<Long> getMemberIds() { return memberIds; }
        public void setMemberIds(List<Long> memberIds) { this.memberIds = memberIds; }
    }
}