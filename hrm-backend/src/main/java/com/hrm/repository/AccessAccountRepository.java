package com.hrm.repository;

import com.hrm.entity.AccessAccount;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AccessAccountRepository extends JpaRepository<AccessAccount, Long> {
    Optional<AccessAccount> findByUsername(String username);
    Optional<AccessAccount> findByEmail(String email);
    List<AccessAccount> findByIsActive(boolean isActive);
    Optional<AccessAccount> findByResetToken(String resetToken);
}