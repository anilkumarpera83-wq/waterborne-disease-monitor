-- Representative development data. It is safe to run repeatedly against an
-- existing development database because the reference records use upserts.

INSERT INTO districts (name, state)
VALUES ('Nalgonda', 'Telangana')
ON CONFLICT (name, state) DO UPDATE SET updated_at = CURRENT_TIMESTAMP;

INSERT INTO mandals (name, district_id)
SELECT 'Devarakonda', id FROM districts WHERE name = 'Nalgonda' AND state = 'Telangana'
ON CONFLICT (name, district_id) DO UPDATE SET updated_at = CURRENT_TIMESTAMP;

INSERT INTO mandals (name, district_id)
SELECT 'Miryalaguda', id FROM districts WHERE name = 'Nalgonda' AND state = 'Telangana'
ON CONFLICT (name, district_id) DO UPDATE SET updated_at = CURRENT_TIMESTAMP;

INSERT INTO villages (name, village_code, mandal_id, population, latitude, longitude, contact_person, contact_phone)
SELECT 'Gandhinagar', 'HW-NLG-001', m.id, 4280, 16.857100, 78.932400, 'ASHA Worker - Gandhinagar', '+91-90000-10001'
FROM mandals m JOIN districts d ON d.id = m.district_id
WHERE m.name = 'Devarakonda' AND d.name = 'Nalgonda'
ON CONFLICT (village_code) DO UPDATE SET
    name = EXCLUDED.name, population = EXCLUDED.population, latitude = EXCLUDED.latitude,
    longitude = EXCLUDED.longitude, contact_person = EXCLUDED.contact_person,
    contact_phone = EXCLUDED.contact_phone, updated_at = CURRENT_TIMESTAMP;

INSERT INTO villages (name, village_code, mandal_id, population, latitude, longitude, contact_person, contact_phone)
SELECT 'Lakshmipuram', 'HW-NLG-002', m.id, 3150, 16.820800, 78.880500, 'ASHA Worker - Lakshmipuram', '+91-90000-10002'
FROM mandals m JOIN districts d ON d.id = m.district_id
WHERE m.name = 'Devarakonda' AND d.name = 'Nalgonda'
ON CONFLICT (village_code) DO UPDATE SET
    name = EXCLUDED.name, population = EXCLUDED.population, latitude = EXCLUDED.latitude,
    longitude = EXCLUDED.longitude, contact_person = EXCLUDED.contact_person,
    contact_phone = EXCLUDED.contact_phone, updated_at = CURRENT_TIMESTAMP;

INSERT INTO villages (name, village_code, mandal_id, population, latitude, longitude, contact_person, contact_phone)
SELECT 'Srinivaspuram', 'HW-NLG-003', m.id, 5680, 16.874400, 79.562700, 'ASHA Worker - Srinivaspuram', '+91-90000-10003'
FROM mandals m JOIN districts d ON d.id = m.district_id
WHERE m.name = 'Miryalaguda' AND d.name = 'Nalgonda'
ON CONFLICT (village_code) DO UPDATE SET
    name = EXCLUDED.name, population = EXCLUDED.population, latitude = EXCLUDED.latitude,
    longitude = EXCLUDED.longitude, contact_person = EXCLUDED.contact_person,
    contact_phone = EXCLUDED.contact_phone, updated_at = CURRENT_TIMESTAMP;

INSERT INTO hospitals (name, hospital_code, village_id, address, phone, email, capacity)
SELECT 'Devarakonda Community Health Centre', 'HW-CHC-DEV', v.id,
       'Main Road, Devarakonda, Nalgonda', '+91-90000-20001', 'chc.devarakonda@hydrowatch.local', 80
FROM villages v WHERE v.village_code = 'HW-NLG-001'
ON CONFLICT (hospital_code) DO UPDATE SET
    name = EXCLUDED.name, village_id = EXCLUDED.village_id, address = EXCLUDED.address,
    phone = EXCLUDED.phone, email = EXCLUDED.email, capacity = EXCLUDED.capacity,
    active = TRUE, updated_at = CURRENT_TIMESTAMP;

INSERT INTO hospitals (name, hospital_code, village_id, address, phone, email, capacity)
SELECT 'Miryalaguda Area Hospital', 'HW-AH-MIR', v.id,
       'Hospital Road, Miryalaguda, Nalgonda', '+91-90000-20002', 'ah.miryalaguda@hydrowatch.local', 150
FROM villages v WHERE v.village_code = 'HW-NLG-003'
ON CONFLICT (hospital_code) DO UPDATE SET
    name = EXCLUDED.name, village_id = EXCLUDED.village_id, address = EXCLUDED.address,
    phone = EXCLUDED.phone, email = EXCLUDED.email, capacity = EXCLUDED.capacity,
    active = TRUE, updated_at = CURRENT_TIMESTAMP;

-- Development accounts only. All seeded passwords are "password" and must be
-- replaced or removed before any non-development deployment.
INSERT INTO users (name, email, password, role, phone, hospital_id)
SELECT 'HydroWatch Administrator', 'admin@hydrowatch.local',
       '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy',
       'ADMIN', '+91-90000-30001', h.id
FROM hospitals h WHERE h.hospital_code = 'HW-CHC-DEV'
ON CONFLICT (email) DO UPDATE SET
    name = EXCLUDED.name, password = EXCLUDED.password, role = EXCLUDED.role,
    phone = EXCLUDED.phone, hospital_id = EXCLUDED.hospital_id, enabled = TRUE,
    updated_at = CURRENT_TIMESTAMP;

INSERT INTO users (name, email, password, role, phone, hospital_id)
SELECT 'Devarakonda Health Worker', 'health.worker@hydrowatch.local',
       '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy',
       'HEALTH_WORKER', '+91-90000-30002', h.id
FROM hospitals h WHERE h.hospital_code = 'HW-CHC-DEV'
ON CONFLICT (email) DO UPDATE SET
    name = EXCLUDED.name, password = EXCLUDED.password, role = EXCLUDED.role,
    phone = EXCLUDED.phone, hospital_id = EXCLUDED.hospital_id, enabled = TRUE,
    updated_at = CURRENT_TIMESTAMP;

INSERT INTO patients (patient_code, name, age, gender, phone, address, village_id, hospital_id, disease, diagnosed_on, status, notes)
SELECT 'HW-P-0001', 'Sample Patient One', 24, 'FEMALE', '+91-90000-40001', 'Gandhinagar', v.id, h.id,
       'DIARRHEA', DATE '2026-07-01', 'RECOVERED', 'Representative seeded record'
FROM villages v CROSS JOIN hospitals h
WHERE v.village_code = 'HW-NLG-001' AND h.hospital_code = 'HW-CHC-DEV'
ON CONFLICT (patient_code) DO UPDATE SET
    name = EXCLUDED.name, age = EXCLUDED.age, gender = EXCLUDED.gender, phone = EXCLUDED.phone,
    address = EXCLUDED.address, village_id = EXCLUDED.village_id, hospital_id = EXCLUDED.hospital_id,
    disease = EXCLUDED.disease, diagnosed_on = EXCLUDED.diagnosed_on, status = EXCLUDED.status,
    notes = EXCLUDED.notes, updated_at = CURRENT_TIMESTAMP;

INSERT INTO patients (patient_code, name, age, gender, phone, address, village_id, hospital_id, disease, diagnosed_on, status, notes)
SELECT 'HW-P-0002', 'Sample Patient Two', 37, 'MALE', '+91-90000-40002', 'Lakshmipuram', v.id, h.id,
       'TYPHOID', DATE '2026-07-03', 'ACTIVE', 'Representative seeded record'
FROM villages v CROSS JOIN hospitals h
WHERE v.village_code = 'HW-NLG-002' AND h.hospital_code = 'HW-CHC-DEV'
ON CONFLICT (patient_code) DO UPDATE SET
    name = EXCLUDED.name, age = EXCLUDED.age, gender = EXCLUDED.gender, phone = EXCLUDED.phone,
    address = EXCLUDED.address, village_id = EXCLUDED.village_id, hospital_id = EXCLUDED.hospital_id,
    disease = EXCLUDED.disease, diagnosed_on = EXCLUDED.diagnosed_on, status = EXCLUDED.status,
    notes = EXCLUDED.notes, updated_at = CURRENT_TIMESTAMP;

INSERT INTO water_quality (village_id, sampled_at, source_type, source_name, ph, turbidity, tds, residual_chlorine, temperature_c, rainfall_mm, reported_cases_7d, tested_by, remarks)
SELECT v.id, TIMESTAMPTZ '2026-07-05 09:30:00+05:30', 'BOREWELL', 'Gandhinagar Borewell 1',
       7.20, 1.10, 220, 0.350, 25.0, 8, 0, u.id, 'Routine sample: within normal range'
FROM villages v CROSS JOIN users u
WHERE v.village_code = 'HW-NLG-001' AND u.email = 'health.worker@hydrowatch.local'
  AND NOT EXISTS (
      SELECT 1 FROM water_quality w
      WHERE w.village_id = v.id AND w.sampled_at = TIMESTAMPTZ '2026-07-05 09:30:00+05:30'
  );

INSERT INTO water_quality (village_id, sampled_at, source_type, source_name, ph, turbidity, tds, residual_chlorine, temperature_c, rainfall_mm, reported_cases_7d, tested_by, remarks)
SELECT v.id, TIMESTAMPTZ '2026-07-12 10:15:00+05:30', 'COMMUNITY_TAP', 'Lakshmipuram Tank Outlet',
       6.30, 11.50, 780, 0.120, 31.0, 128, 14, u.id, 'High turbidity after rainfall; immediate follow-up required'
FROM villages v CROSS JOIN users u
WHERE v.village_code = 'HW-NLG-002' AND u.email = 'health.worker@hydrowatch.local'
  AND NOT EXISTS (
      SELECT 1 FROM water_quality w
      WHERE w.village_id = v.id AND w.sampled_at = TIMESTAMPTZ '2026-07-12 10:15:00+05:30'
  );

INSERT INTO water_quality (village_id, sampled_at, source_type, source_name, ph, turbidity, tds, residual_chlorine, temperature_c, rainfall_mm, reported_cases_7d, tested_by, remarks)
SELECT v.id, TIMESTAMPTZ '2026-07-15 08:45:00+05:30', 'OPEN_WELL', 'Srinivaspuram Well 2',
       7.50, 7.80, 670, 0.180, 32.0, 82, 10, u.id, 'Sample needs retesting and source inspection'
FROM villages v CROSS JOIN users u
WHERE v.village_code = 'HW-NLG-003' AND u.email = 'health.worker@hydrowatch.local'
  AND NOT EXISTS (
      SELECT 1 FROM water_quality w
      WHERE w.village_id = v.id AND w.sampled_at = TIMESTAMPTZ '2026-07-15 08:45:00+05:30'
  );

INSERT INTO predictions (village_id, water_quality_id, model_version, risk_score, risk_level, predicted_cases, recommendations, feature_snapshot)
SELECT v.id, w.id, 'hydrowatch-risk-v1', 84.60, 'CRITICAL', 20,
       'Inspect the source, restore chlorination, issue a safe-water advisory, and collect a confirmatory sample.',
       '{"ph":6.3,"turbidity":11.5,"tds":780,"residual_chlorine":0.12,"temperature_c":31,"rainfall_mm":128,"reported_cases_7d":14,"population_density":3150}'
FROM villages v JOIN water_quality w ON w.village_id = v.id
WHERE v.village_code = 'HW-NLG-002' AND w.sampled_at = TIMESTAMPTZ '2026-07-12 10:15:00+05:30'
  AND NOT EXISTS (SELECT 1 FROM predictions p WHERE p.water_quality_id = w.id);

INSERT INTO predictions (village_id, water_quality_id, model_version, risk_score, risk_level, predicted_cases, recommendations, feature_snapshot)
SELECT v.id, w.id, 'hydrowatch-risk-v1', 58.40, 'HIGH', 11,
       'Retest the water source, improve filtration, and increase disease surveillance.',
       '{"ph":7.5,"turbidity":7.8,"tds":670,"residual_chlorine":0.18,"temperature_c":32,"rainfall_mm":82,"reported_cases_7d":10,"population_density":5680}'
FROM villages v JOIN water_quality w ON w.village_id = v.id
WHERE v.village_code = 'HW-NLG-003' AND w.sampled_at = TIMESTAMPTZ '2026-07-15 08:45:00+05:30'
  AND NOT EXISTS (SELECT 1 FROM predictions p WHERE p.water_quality_id = w.id);

INSERT INTO alerts (village_id, prediction_id, alert_type, severity, title, message, status)
SELECT v.id, p.id, 'WATER_QUALITY', 'CRITICAL', 'Critical water-risk prediction for Lakshmipuram',
       'Turbidity, TDS, chlorine, rainfall, and recent reported cases require urgent field action.', 'OPEN'
FROM villages v JOIN predictions p ON p.village_id = v.id
WHERE v.village_code = 'HW-NLG-002' AND p.risk_level = 'CRITICAL'
  AND NOT EXISTS (SELECT 1 FROM alerts a WHERE a.prediction_id = p.id AND a.alert_type = 'WATER_QUALITY');

INSERT INTO alerts (village_id, prediction_id, alert_type, severity, title, message, status)
SELECT v.id, p.id, 'DISEASE_SURVEILLANCE', 'HIGH', 'Elevated water-risk prediction for Srinivaspuram',
       'Arrange a confirmatory water test and increase community disease surveillance.', 'OPEN'
FROM villages v JOIN predictions p ON p.village_id = v.id
WHERE v.village_code = 'HW-NLG-003' AND p.risk_level = 'HIGH'
  AND NOT EXISTS (SELECT 1 FROM alerts a WHERE a.prediction_id = p.id AND a.alert_type = 'DISEASE_SURVEILLANCE');
