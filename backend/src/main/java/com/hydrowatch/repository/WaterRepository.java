package com.hydrowatch.repository;

import com.hydrowatch.entity.WaterQuality;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface WaterRepository extends JpaRepository<WaterQuality, Long> {
    Optional<WaterQuality> findFirstByVillageIdOrderBySampleDateDesc(Long villageId);
    long countBySafeFalse();
}
