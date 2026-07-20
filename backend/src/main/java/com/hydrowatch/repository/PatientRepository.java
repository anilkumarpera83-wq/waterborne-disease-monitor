package com.hydrowatch.repository;

import com.hydrowatch.entity.Patient;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PatientRepository extends JpaRepository<Patient, Long> {
    long countByVillageId(Long villageId);
}
