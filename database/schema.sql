-- HydroWatch PostgreSQL schema
-- This file is mounted into the PostgreSQL container on first startup.

CREATE TABLE IF NOT EXISTS districts (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    state VARCHAR(120) NOT NULL DEFAULT 'Telangana',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_district_name_state UNIQUE (name, state)
);

CREATE TABLE IF NOT EXISTS mandals (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    district_id BIGINT NOT NULL REFERENCES districts(id) ON DELETE RESTRICT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_mandal_name_district UNIQUE (name, district_id)
);

CREATE TABLE IF NOT EXISTS villages (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(160) NOT NULL,
    village_code VARCHAR(40) NOT NULL UNIQUE,
    mandal_id BIGINT NOT NULL REFERENCES mandals(id) ON DELETE RESTRICT,
    population INTEGER NOT NULL DEFAULT 0 CHECK (population >= 0),
    latitude NUMERIC(9, 6),
    longitude NUMERIC(9, 6),
    contact_person VARCHAR(160),
    contact_phone VARCHAR(30),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_village_name_mandal UNIQUE (name, mandal_id),
    CONSTRAINT chk_village_latitude CHECK (latitude IS NULL OR latitude BETWEEN -90 AND 90),
    CONSTRAINT chk_village_longitude CHECK (longitude IS NULL OR longitude BETWEEN -180 AND 180)
);

CREATE TABLE IF NOT EXISTS hospitals (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    hospital_code VARCHAR(40) NOT NULL UNIQUE,
    village_id BIGINT REFERENCES villages(id) ON DELETE SET NULL,
    address TEXT,
    phone VARCHAR(30),
    email VARCHAR(254),
    capacity INTEGER NOT NULL DEFAULT 0 CHECK (capacity >= 0),
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS users (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(160) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(40) NOT NULL,
    phone VARCHAR(30),
    hospital_id BIGINT REFERENCES hospitals(id) ON DELETE SET NULL,
    enabled BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Disease is intentionally a VARCHAR value because the backend owns Disease as
-- a Java enum. This avoids divergent database and application enum definitions.
CREATE TABLE IF NOT EXISTS patients (
    id BIGSERIAL PRIMARY KEY,
    patient_code VARCHAR(40) NOT NULL UNIQUE,
    name VARCHAR(160) NOT NULL,
    age INTEGER CHECK (age IS NULL OR age BETWEEN 0 AND 130),
    gender VARCHAR(30),
    phone VARCHAR(30),
    address TEXT,
    village_id BIGINT REFERENCES villages(id) ON DELETE SET NULL,
    hospital_id BIGINT REFERENCES hospitals(id) ON DELETE SET NULL,
    disease VARCHAR(60) NOT NULL,
    diagnosed_on DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(30) NOT NULL DEFAULT 'ACTIVE',
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS water_quality (
    id BIGSERIAL PRIMARY KEY,
    village_id BIGINT NOT NULL REFERENCES villages(id) ON DELETE RESTRICT,
    sampled_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    source_type VARCHAR(60) NOT NULL DEFAULT 'COMMUNITY_TAP',
    source_name VARCHAR(160),
    ph NUMERIC(5, 2) NOT NULL CHECK (ph BETWEEN 0 AND 14),
    turbidity NUMERIC(10, 2) NOT NULL CHECK (turbidity >= 0),
    tds NUMERIC(10, 2) NOT NULL CHECK (tds >= 0),
    residual_chlorine NUMERIC(8, 3) NOT NULL CHECK (residual_chlorine >= 0),
    temperature_c NUMERIC(6, 2),
    rainfall_mm NUMERIC(10, 2) NOT NULL DEFAULT 0 CHECK (rainfall_mm >= 0),
    reported_cases_7d INTEGER NOT NULL DEFAULT 0 CHECK (reported_cases_7d >= 0),
    tested_by BIGINT REFERENCES users(id) ON DELETE SET NULL,
    remarks TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS predictions (
    id BIGSERIAL PRIMARY KEY,
    village_id BIGINT NOT NULL REFERENCES villages(id) ON DELETE RESTRICT,
    water_quality_id BIGINT REFERENCES water_quality(id) ON DELETE SET NULL,
    model_version VARCHAR(100) NOT NULL,
    risk_score NUMERIC(5, 2) NOT NULL CHECK (risk_score BETWEEN 0 AND 100),
    risk_level VARCHAR(30) NOT NULL,
    predicted_cases INTEGER NOT NULL DEFAULT 0 CHECK (predicted_cases >= 0),
    recommendations TEXT,
    feature_snapshot TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS alerts (
    id BIGSERIAL PRIMARY KEY,
    village_id BIGINT NOT NULL REFERENCES villages(id) ON DELETE RESTRICT,
    prediction_id BIGINT REFERENCES predictions(id) ON DELETE SET NULL,
    alert_type VARCHAR(60) NOT NULL,
    severity VARCHAR(30) NOT NULL,
    title VARCHAR(240) NOT NULL,
    message TEXT NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'OPEN',
    acknowledged_by BIGINT REFERENCES users(id) ON DELETE SET NULL,
    acknowledged_at TIMESTAMPTZ,
    resolved_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_mandals_district_id ON mandals(district_id);
CREATE INDEX IF NOT EXISTS idx_villages_mandal_id ON villages(mandal_id);
CREATE INDEX IF NOT EXISTS idx_hospitals_village_id ON hospitals(village_id);
CREATE INDEX IF NOT EXISTS idx_users_hospital_id ON users(hospital_id);
CREATE INDEX IF NOT EXISTS idx_patients_village_id ON patients(village_id);
CREATE INDEX IF NOT EXISTS idx_patients_hospital_id ON patients(hospital_id);
CREATE INDEX IF NOT EXISTS idx_patients_disease_diagnosed_on ON patients(disease, diagnosed_on DESC);
CREATE INDEX IF NOT EXISTS idx_water_quality_village_sampled_at ON water_quality(village_id, sampled_at DESC);
CREATE INDEX IF NOT EXISTS idx_predictions_village_created_at ON predictions(village_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_alerts_status_severity ON alerts(status, severity, created_at DESC);

CREATE OR REPLACE FUNCTION hydrowatch_set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_districts_updated_at ON districts;
CREATE TRIGGER trg_districts_updated_at BEFORE UPDATE ON districts
FOR EACH ROW EXECUTE FUNCTION hydrowatch_set_updated_at();

DROP TRIGGER IF EXISTS trg_mandals_updated_at ON mandals;
CREATE TRIGGER trg_mandals_updated_at BEFORE UPDATE ON mandals
FOR EACH ROW EXECUTE FUNCTION hydrowatch_set_updated_at();

DROP TRIGGER IF EXISTS trg_villages_updated_at ON villages;
CREATE TRIGGER trg_villages_updated_at BEFORE UPDATE ON villages
FOR EACH ROW EXECUTE FUNCTION hydrowatch_set_updated_at();

DROP TRIGGER IF EXISTS trg_hospitals_updated_at ON hospitals;
CREATE TRIGGER trg_hospitals_updated_at BEFORE UPDATE ON hospitals
FOR EACH ROW EXECUTE FUNCTION hydrowatch_set_updated_at();

DROP TRIGGER IF EXISTS trg_users_updated_at ON users;
CREATE TRIGGER trg_users_updated_at BEFORE UPDATE ON users
FOR EACH ROW EXECUTE FUNCTION hydrowatch_set_updated_at();

DROP TRIGGER IF EXISTS trg_patients_updated_at ON patients;
CREATE TRIGGER trg_patients_updated_at BEFORE UPDATE ON patients
FOR EACH ROW EXECUTE FUNCTION hydrowatch_set_updated_at();

DROP TRIGGER IF EXISTS trg_water_quality_updated_at ON water_quality;
CREATE TRIGGER trg_water_quality_updated_at BEFORE UPDATE ON water_quality
FOR EACH ROW EXECUTE FUNCTION hydrowatch_set_updated_at();

DROP TRIGGER IF EXISTS trg_alerts_updated_at ON alerts;
CREATE TRIGGER trg_alerts_updated_at BEFORE UPDATE ON alerts
FOR EACH ROW EXECUTE FUNCTION hydrowatch_set_updated_at();
