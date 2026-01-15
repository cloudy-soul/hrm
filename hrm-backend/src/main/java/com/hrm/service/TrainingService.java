package com.hrm.service;

import com.hrm.entity.Employee;
import com.hrm.entity.EmployeeTraining;
import com.hrm.repository.EmployeeRepository;
import com.hrm.repository.EmployeeTrainingRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;

@Service
public class TrainingService {

    private final EmployeeTrainingRepository trainingRepository;
    private final EmployeeRepository employeeRepository;

    public TrainingService(EmployeeTrainingRepository trainingRepository, EmployeeRepository employeeRepository) {
        this.trainingRepository = trainingRepository;
        this.employeeRepository = employeeRepository;
    }

    public EmployeeTraining assignTraining(Long employeeId, String title, String description, String duration) {
        Employee employee = employeeRepository.findById(employeeId)
                .orElseThrow(() -> new RuntimeException("Employee not found with id: " + employeeId));

        EmployeeTraining training = new EmployeeTraining();
        training.setEmployee(employee);
        training.setSkillName(title);
        training.setDescription(description);
        training.setDuration(duration);
        training.setStatus(EmployeeTraining.TrainingStatus.PENDING);

        return trainingRepository.save(training);
    }

    public List<EmployeeTraining> getEmployeeTrainings(Long employeeId) {
        return trainingRepository.findByEmployeeId(employeeId);
    }

    public EmployeeTraining startTraining(Long trainingId) {
        EmployeeTraining training = trainingRepository.findById(trainingId)
                .orElseThrow(() -> new RuntimeException("Training not found with id: " + trainingId));
        
        training.setStatus(EmployeeTraining.TrainingStatus.IN_PROGRESS);
        training.setStartDate(LocalDate.now());
        return trainingRepository.save(training);
    }

    @Transactional
    public EmployeeTraining finishTraining(Long trainingId) {
        EmployeeTraining training = trainingRepository.findById(trainingId)
                .orElseThrow(() -> new RuntimeException("Training not found with id: " + trainingId));

        training.setStatus(EmployeeTraining.TrainingStatus.COMPLETED);
        training.setCompletionDate(LocalDate.now());

        // Add skill to employee profile
        training.getEmployee().getSkills().add(training.getSkillName());
        employeeRepository.save(training.getEmployee());

        return trainingRepository.save(training);
    }
}