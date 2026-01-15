package com.hrm.service;

import com.hrm.entity.AuditLog;
import com.hrm.repository.AuditLogRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class AuditLogService {

    private final AuditLogRepository auditLogRepository;

    public AuditLogService(AuditLogRepository auditLogRepository) {
        this.auditLogRepository = auditLogRepository;
    }

    @Transactional
    public void logAction(String action, String performedBy, Long targetId, String targetType, String details) {
        AuditLog log = new AuditLog(action, performedBy, targetId, targetType, details);
        auditLogRepository.save(log);
    }

    @Transactional(readOnly = true)
    public List<AuditLog> findAllAuditLogs() {
        return auditLogRepository.findAll();
    }
}