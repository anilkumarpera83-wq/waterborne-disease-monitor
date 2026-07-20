package com.hydrowatch.entity;

import jakarta.persistence.*;
import java.time.LocalDate;

@Entity
@Table(name = "water_quality")
public class WaterQuality {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id;
    @ManyToOne(fetch = FetchType.LAZY) @JoinColumn(name = "village_id", nullable = false) private Village village;
    @Column(name = "sample_date", nullable = false) private LocalDate sampleDate = LocalDate.now();
    private Double ph;
    private Double turbidity;
    private Double tds;
    private Double chlorine;
    private Double ecoli;
    @Column(nullable = false) private boolean safe;
    @Column(length = 1000) private String notes;
    public Long getId() { return id; }
    public Village getVillage() { return village; }
    public void setVillage(Village village) { this.village = village; }
    public LocalDate getSampleDate() { return sampleDate; }
    public void setSampleDate(LocalDate sampleDate) { this.sampleDate = sampleDate; }
    public Double getPh() { return ph; }
    public void setPh(Double ph) { this.ph = ph; }
    public Double getTurbidity() { return turbidity; }
    public void setTurbidity(Double turbidity) { this.turbidity = turbidity; }
    public Double getTds() { return tds; }
    public void setTds(Double tds) { this.tds = tds; }
    public Double getChlorine() { return chlorine; }
    public void setChlorine(Double chlorine) { this.chlorine = chlorine; }
    public Double getEcoli() { return ecoli; }
    public void setEcoli(Double ecoli) { this.ecoli = ecoli; }
    public boolean isSafe() { return safe; }
    public void setSafe(boolean safe) { this.safe = safe; }
    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
}
