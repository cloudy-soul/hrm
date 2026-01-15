package com.hrm.service;

import com.hrm.entity.AccessAccount;
import com.hrm.repository.AccessAccountRepository;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

@Service
public class UserDetailsServiceImpl implements UserDetailsService {

    private final AccessAccountRepository accessAccountRepository;

    public UserDetailsServiceImpl(AccessAccountRepository accessAccountRepository) {
        this.accessAccountRepository = accessAccountRepository;
    }

    @Override
    public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
        AccessAccount account = accessAccountRepository.findByUsername(username)
                // Re-fetch by ID to ensure JPA loads the correct subclass (Employee or Admin)
                .flatMap(user -> accessAccountRepository.findById(user.getId()))
                .orElseThrow(() -> new UsernameNotFoundException("User not found with username: " + username));
        
        return new CustomUserDetails(account);
    }
}