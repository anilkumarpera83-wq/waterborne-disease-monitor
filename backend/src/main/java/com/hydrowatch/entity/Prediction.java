package com.hydrowatch.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "predictions")
public class Prediction {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id;
    @ManyToOne(fetch = FetchType.LAZY) @JoinColumn(name = "village_id", nullable = false) private Village village;
    @Column(name = "predicted_at", nullable = false) private LocalDateTime predictedAt = LocalDateTime.now();
    @Column(name = "risk_score", nullable = false) private Double riskScore;
    @Column(name = "risk_level", nullable = false) private String riskLevel;
    @Column(name = "cases_forecast") private Integer casesForecast;
    @Column(length = 2000) private String recommendations;
    public Long getId() { return id; }
    public Village getVillage() { return village; }
    public void setVillage(Village village) { this.village = village; }
    public LocalDateTime getPredictedAt() { return predictedAt; }
    public void setPredictedAt(LocalDateTime predictedAt) { this.predictedAt = predictedAt; }
    public Double getRiskScore() { return riskScore; }
    public void setRiskScore(Double riskScore) { this.riskScore = riskScore; }
    public String getRiskLevel() { return riskLevel; }
    public void setRiskLevel(String riskLevel) { this.riskLevel = riskLevel; }
    public Integer getCasesForecast() { return casesForecast; }
    public void setCasesForecast(Integer casesForecast) { this.casesForecast = casesForecast; }
    public String getRecommendations() { return recommendations; }
    public void setRecommendations(String recommendations) { this.recommendations = recommendations; }
}
