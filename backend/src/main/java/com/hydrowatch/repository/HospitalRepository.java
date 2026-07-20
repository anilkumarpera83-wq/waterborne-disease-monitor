package com.hydrowatch.repository;

import com.hydrowatch.entity.Hospital;
import org.springframework.data.jpa.repository.JpaRepository;

public interface HospitalRepository extends JpaRepository<Hospital, Long> { }
