package com.hydrowatch.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "patients")
public class Patient {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id;
    @Column(name = "full_name", nullable = false) private String fullName;
    private Integer age;
    private String gender;
    private String phone;
    @Enumerated(EnumType.STRING) @Column(nullable = false) private Disease disease;
    @ManyToOne(fetch = FetchType.LAZY) @JoinColumn(name = "village_id") private Village village;
    @Column(name = "hospital_name") private String hospitalName;
    @Column(name = "reported_at", nullable = false) private LocalDateTime reportedAt = LocalDateTime.now();
    public Long getId() { return id; }
    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }
    public Integer getAge() { return age; }
    public void setAge(Integer age) { this.age = age; }
    public String getGender() { return gender; }
    public void setGender(String gender) { this.gender = gender; }
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    public Disease getDisease() { return disease; }
    public void setDisease(Disease disease) { this.disease = disease; }
    public Village getVillage() { return village; }
    public void setVillage(Village village) { this.village = village; }
    public String getHospitalName() { return hospitalName; }
    public void setHospitalName(String hospitalName) { this.hospitalName = hospitalName; }
    public LocalDateTime getReportedAt() { return reportedAt; }
    public void setReportedAt(LocalDateTime reportedAt) { this.reportedAt = reportedAt; }
}
