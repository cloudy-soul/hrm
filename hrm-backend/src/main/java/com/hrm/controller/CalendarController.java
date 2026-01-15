package com.hrm.controller;

import com.hrm.service.CalendarService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/calendar")
public class CalendarController {

    private final CalendarService calendarService;

    public CalendarController(CalendarService calendarService) {
        this.calendarService = calendarService;
    }

    @GetMapping("/employee/{employeeId}")
    public ResponseEntity<List<CalendarEventDto>> getEmployeeCalendar(@PathVariable Long employeeId) {
        return ResponseEntity.ok(calendarService.getCalendarEvents(employeeId));
    }
}