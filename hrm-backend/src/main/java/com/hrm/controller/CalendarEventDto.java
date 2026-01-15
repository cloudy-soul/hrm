package com.hrm.controller;

import lombok.Data;
import java.time.LocalDate;

@Data
public class CalendarEventDto {
    private Long id;
    private String title;
    private LocalDate start;
    private LocalDate end;
    private String type; // "TASK" or "LEAVE"
    private String status;
    private String description;
}