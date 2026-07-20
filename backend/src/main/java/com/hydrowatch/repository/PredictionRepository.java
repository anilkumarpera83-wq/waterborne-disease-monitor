package com.hydrowatch.repository;

import com.hydrowatch.entity.Prediction;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PredictionRepository extends JpaRepository<Prediction, Long> { }
