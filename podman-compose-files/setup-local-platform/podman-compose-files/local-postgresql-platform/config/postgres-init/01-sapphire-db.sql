-- Create Sapphire database
-- This script runs before other initialization scripts (00- prefix ensures it runs first)
-- Note: This script runs in the context of POSTGRES_DB (myapp_db by default)
-- We need to connect to the postgres database to create new databases

-- Switch to postgres database and create sapphire
\c postgres

-- Create the sapphire database if it doesn't exist
SELECT 'CREATE DATABASE sapphire'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'sapphire')\gexec

-- Grant all privileges to the admin user on sapphire database
GRANT ALL PRIVILEGES ON DATABASE sapphire TO admin;

-- Log completion
DO $$
BEGIN
    RAISE NOTICE 'Sapphire database created successfully!';
END $$;

-- Switch to sapphire database to set up TimescaleDB and create hypertables
\c sapphire

-- Enable TimescaleDB extension
CREATE EXTENSION IF NOT EXISTS timescaledb;

-- Enable pgvector extension for vector similarity search
CREATE EXTENSION IF NOT EXISTS vector;

-- Log extensions setup
DO $$
BEGIN
    RAISE NOTICE 'TimescaleDB extension enabled!';
    RAISE NOTICE 'pgvector extension enabled!';
END $$;

-- Create metrics tables with proper schema for Kafka Connect JDBC Sink
-- These tables will be converted to hypertables after creation

-- HeartRate metrics table
CREATE TABLE IF NOT EXISTS heartrate (
    request_id TEXT,
    device_id TEXT,
    user_id TEXT NOT NULL,
    scope_name TEXT,
    scope_version TEXT,
    metric_name TEXT NOT NULL,
    unit TEXT,
    attributes JSONB,
    start_time BIGINT,
    time BIGINT NOT NULL,
    metric_value DOUBLE PRECISION,
    ingestion_timestamp TIMESTAMP,
    ingestion_time TIMESTAMP,
    schema_version TEXT,
    PRIMARY KEY (time, user_id, metric_name)
);

-- BloodPressure metrics table
CREATE TABLE IF NOT EXISTS bloodpressure (
    request_id TEXT,
    device_id TEXT,
    user_id TEXT NOT NULL,
    scope_name TEXT,
    scope_version TEXT,
    metric_name TEXT NOT NULL,
    unit TEXT,
    attributes JSONB,
    start_time BIGINT,
    time BIGINT NOT NULL,
    metric_value DOUBLE PRECISION,
    ingestion_timestamp TIMESTAMP,
    ingestion_time TIMESTAMP,
    schema_version TEXT,
    PRIMARY KEY (time, user_id, metric_name)
);

-- Glucose metrics table
CREATE TABLE IF NOT EXISTS glucose (
    request_id TEXT,
    device_id TEXT,
    user_id TEXT NOT NULL,
    scope_name TEXT,
    scope_version TEXT,
    metric_name TEXT NOT NULL,
    unit TEXT,
    attributes JSONB,
    start_time BIGINT,
    time BIGINT NOT NULL,
    metric_value DOUBLE PRECISION,
    ingestion_timestamp TIMESTAMP,
    ingestion_time TIMESTAMP,
    schema_version TEXT,
    PRIMARY KEY (time, user_id, metric_name)
);

-- SpO2 metrics table
CREATE TABLE IF NOT EXISTS spo2 (
    request_id TEXT,
    device_id TEXT,
    user_id TEXT NOT NULL,
    scope_name TEXT,
    scope_version TEXT,
    metric_name TEXT NOT NULL,
    unit TEXT,
    attributes JSONB,
    start_time BIGINT,
    time BIGINT NOT NULL,
    metric_value DOUBLE PRECISION,
    ingestion_timestamp TIMESTAMP,
    ingestion_time TIMESTAMP,
    schema_version TEXT,
    PRIMARY KEY (time, user_id, metric_name)
);

-- Activity metrics table
CREATE TABLE IF NOT EXISTS activity (
    request_id TEXT,
    device_id TEXT,
    user_id TEXT NOT NULL,
    scope_name TEXT,
    scope_version TEXT,
    metric_name TEXT NOT NULL,
    unit TEXT,
    attributes JSONB,
    start_time BIGINT,
    time BIGINT NOT NULL,
    metric_value DOUBLE PRECISION,
    ingestion_timestamp TIMESTAMP,
    ingestion_time TIMESTAMP,
    schema_version TEXT,
    PRIMARY KEY (time, user_id, metric_name)
);

-- Sleep metrics table
CREATE TABLE IF NOT EXISTS sleep (
    request_id TEXT,
    device_id TEXT,
    user_id TEXT NOT NULL,
    scope_name TEXT,
    scope_version TEXT,
    metric_name TEXT NOT NULL,
    unit TEXT,
    attributes JSONB,
    start_time BIGINT,
    time BIGINT NOT NULL,
    metric_value DOUBLE PRECISION,
    ingestion_timestamp TIMESTAMP,
    ingestion_time TIMESTAMP,
    schema_version TEXT,
    PRIMARY KEY (time, user_id, metric_name)
);

-- Workout metrics table
CREATE TABLE IF NOT EXISTS workout (
    request_id TEXT,
    device_id TEXT,
    user_id TEXT NOT NULL,
    scope_name TEXT,
    scope_version TEXT,
    metric_name TEXT NOT NULL,
    unit TEXT,
    attributes JSONB,
    start_time BIGINT,
    time BIGINT NOT NULL,
    metric_value DOUBLE PRECISION,
    ingestion_timestamp TIMESTAMP,
    ingestion_time TIMESTAMP,
    schema_version TEXT,
    PRIMARY KEY (time, user_id, metric_name)
);

-- Devices table (for device metadata)
CREATE TABLE IF NOT EXISTS devices (
    device_id TEXT PRIMARY KEY,
    device_type TEXT,
    device_manufacturer TEXT,
    device_model TEXT,
    user_id TEXT,
    app_version TEXT
);

-- Log tables creation
DO $$
BEGIN
    RAISE NOTICE 'Metrics tables created successfully!';
END $$;

-- Convert tables to TimescaleDB hypertables
-- Using 'time' column as the time dimension
-- Chunk interval of 1 day is optimal for health metrics data

SELECT create_hypertable('heartrate', 'time',
    chunk_time_interval => 86400000000000::bigint,
    if_not_exists => TRUE);

SELECT create_hypertable('bloodpressure', 'time',
    chunk_time_interval => 86400000000000::bigint,
    if_not_exists => TRUE);

SELECT create_hypertable('glucose', 'time',
    chunk_time_interval => 86400000000000::bigint,
    if_not_exists => TRUE);

SELECT create_hypertable('spo2', 'time',
    chunk_time_interval => 86400000000000::bigint,
    if_not_exists => TRUE);

SELECT create_hypertable('activity', 'time',
    chunk_time_interval => 86400000000000::bigint,
    if_not_exists => TRUE);

SELECT create_hypertable('sleep', 'time',
    chunk_time_interval => 86400000000000::bigint,
    if_not_exists => TRUE);

SELECT create_hypertable('workout', 'time',
    chunk_time_interval => 86400000000000::bigint,
    if_not_exists => TRUE);

-- Log hypertables creation
DO $$
BEGIN
    RAISE NOTICE 'All metrics tables converted to TimescaleDB hypertables!';
    RAISE NOTICE 'Chunk interval: 1 day (86400000000000 nanoseconds)';
END $$;

-- Create indexes for common query patterns
CREATE INDEX IF NOT EXISTS idx_heartrate_user_time ON heartrate (user_id, time DESC);
CREATE INDEX IF NOT EXISTS idx_bloodpressure_user_time ON bloodpressure (user_id, time DESC);
CREATE INDEX IF NOT EXISTS idx_glucose_user_time ON glucose (user_id, time DESC);
CREATE INDEX IF NOT EXISTS idx_spo2_user_time ON spo2 (user_id, time DESC);
CREATE INDEX IF NOT EXISTS idx_activity_user_time ON activity (user_id, time DESC);
CREATE INDEX IF NOT EXISTS idx_sleep_user_time ON sleep (user_id, time DESC);
CREATE INDEX IF NOT EXISTS idx_workout_user_time ON workout (user_id, time DESC);

-- Create indexes on device_id for joins
CREATE INDEX IF NOT EXISTS idx_heartrate_device ON heartrate (device_id);
CREATE INDEX IF NOT EXISTS idx_bloodpressure_device ON bloodpressure (device_id);
CREATE INDEX IF NOT EXISTS idx_glucose_device ON glucose (device_id);
CREATE INDEX IF NOT EXISTS idx_spo2_device ON spo2 (device_id);
CREATE INDEX IF NOT EXISTS idx_activity_device ON activity (device_id);
CREATE INDEX IF NOT EXISTS idx_sleep_device ON sleep (device_id);
CREATE INDEX IF NOT EXISTS idx_workout_device ON workout (device_id);

-- Log indexes creation
DO $$
BEGIN
    RAISE NOTICE 'Indexes created for optimized query performance!';
END $$;

-- Made with Bob


CREATE TABLE partner (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    partner_code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    partner_type VARCHAR(50) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'DRAFT',
    onboarding_date TIMESTAMP,
    country VARCHAR(50) NOT NULL,
    timezone VARCHAR(50) NOT NULL,
    contact_email VARCHAR(255) NOT NULL,
    contact_phone VARCHAR(50),
    
    -- Metadata as JSONB
    labels JSONB DEFAULT '{}',
    annotations JSONB DEFAULT '{}',
    tags JSONB DEFAULT '[]',
    links JSONB DEFAULT '[]',
    
    -- Audit fields
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(100),
    updated_by VARCHAR(100),
    
    -- Constraints
    CONSTRAINT chk_partner_status CHECK (status IN ('DRAFT', 'SUBMITTED', 'VERIFIED', 'ACTIVE', 'SUSPENDED', 'TERMINATED','REJECTED')),
    CONSTRAINT chk_partner_type CHECK (partner_type IN ('GYM', 'LAB', 'INSURER', 'CORPORATE', 'CLINIC', 'PHARMACY','FITNESS_CENTER','HOSPITAL')),
    CONSTRAINT chk_partner_email CHECK (contact_email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

-- Indexes for partner table
CREATE INDEX idx_partner_code ON partner(partner_code);
CREATE INDEX idx_partner_status ON partner(status);
CREATE INDEX idx_partner_type ON partner(partner_type);
CREATE INDEX idx_partner_country ON partner(country);
CREATE INDEX idx_partner_labels ON partner USING GIN(labels);
CREATE INDEX idx_partner_tags ON partner USING GIN(tags);
CREATE INDEX idx_partner_created_at ON partner(created_at);

-- Comments
COMMENT ON TABLE partner IS 'Main partner information with JSONB metadata support';
COMMENT ON COLUMN partner.labels IS 'Key-value pairs for categorization (e.g., tier, region)';
COMMENT ON COLUMN partner.annotations IS 'Key-value pairs for internal metadata';
COMMENT ON COLUMN partner.tags IS 'Array of string tags for flexible categorization';
COMMENT ON COLUMN partner.links IS 'Array of related links (website, support, etc.)';

-- ============================================
-- Partner Address Table
-- ============================================
CREATE TABLE partner_address (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    partner_id UUID NOT NULL REFERENCES partner(id) ON DELETE CASCADE,
    address_type VARCHAR(30) NOT NULL,
    line1 TEXT NOT NULL,
    line2 TEXT,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    country VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20) NOT NULL,
    
    -- Audit fields
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Constraints
    CONSTRAINT chk_address_type CHECK (address_type IN ('REGISTERED', 'OPERATIONAL', 'BILLING', 'SHIPPING'))
);

-- Indexes for partner_address table
CREATE INDEX idx_partner_address_partner_id ON partner_address(partner_id);
CREATE INDEX idx_partner_address_type ON partner_address(address_type);
CREATE INDEX idx_partner_address_country ON partner_address(country);

-- Comments
COMMENT ON TABLE partner_address IS 'Partner addresses (registered, operational, etc.)';

-- ============================================
-- Partner KYC Table
-- ============================================
CREATE TABLE partner_kyc (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    partner_id UUID NOT NULL REFERENCES partner(id) ON DELETE CASCADE,
    document_type VARCHAR(50) NOT NULL,
    document_number VARCHAR(100) NOT NULL,
    document_url TEXT,
    verification_status VARCHAR(30) NOT NULL DEFAULT 'PENDING',
    verified_at TIMESTAMP,
    verified_by VARCHAR(100),
    rejection_reason TEXT,
    
    -- Audit fields
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Constraints
    UNIQUE(partner_id, document_type),
    CONSTRAINT chk_kyc_status CHECK (verification_status IN ('PENDING', 'VERIFIED', 'REJECTED', 'EXPIRED')),
    CONSTRAINT chk_kyc_document_type CHECK (document_type IN ('GST', 'PAN', 'LICENSE', 'INCORPORATION_CERT', 'TAX_ID', 'BUSINESS_LICENSE'))
);

-- Indexes for partner_kyc table
CREATE INDEX idx_partner_kyc_partner_id ON partner_kyc(partner_id);
CREATE INDEX idx_partner_kyc_status ON partner_kyc(verification_status);
CREATE INDEX idx_partner_kyc_document_type ON partner_kyc(document_type);

-- Comments
COMMENT ON TABLE partner_kyc IS 'Partner KYC documents and verification status';
-- Note: updated_at timestamp is managed by JPA @PreUpdate in Java code


-- ============================================
-- Verification
-- ============================================
SELECT 'Partner tables created successfully!' AS status;
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' AND table_name LIKE 'partner%'
ORDER BY table_name;

-- Made with Bob

-- ============================================
-- Partner Service Table
-- ============================================
CREATE TABLE partner_service (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    partner_id UUID NOT NULL REFERENCES partner(id) ON DELETE CASCADE,
    service_code VARCHAR(100) NOT NULL,
    name VARCHAR(255) NOT NULL,
    category VARCHAR(50) NOT NULL,
    service_type VARCHAR(50) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'DRAFT',
    description TEXT,
    
    -- Metadata as JSONB
    labels JSONB DEFAULT '{}',
    annotations JSONB DEFAULT '{}',
    tags JSONB DEFAULT '[]',
    links JSONB DEFAULT '[]',
    
    -- Audit fields
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(100),
    updated_by VARCHAR(100),
    
    -- Constraints
    UNIQUE (partner_id, service_code),
    CONSTRAINT chk_service_status CHECK (status IN ('DRAFT', 'REVIEW', 'ACTIVE', 'PAUSED', 'RETIRED','REJECTED')),
    CONSTRAINT chk_service_category CHECK (category IN ('FITNESS', 'NUTRITION', 'MENTAL_HEALTH', 'DIAGNOSTICS', 'TELEMEDICINE', 'WELLNESS_COACHING','REHABILITATION', 'MEDICINE', 'PREVENTIVE_CARE', 'URGENT_CARE', 'WELLNESS_EVENT')),
    CONSTRAINT chk_service_type CHECK (service_type IN ('DIGITAL', 'PHYSICAL', 'HYBRID'))
);

-- Indexes for partner_service table
CREATE INDEX idx_service_partner_id ON partner_service(partner_id);
CREATE INDEX idx_service_code ON partner_service(service_code);
CREATE INDEX idx_service_status ON partner_service(status);
CREATE INDEX idx_service_category ON partner_service(category);
CREATE INDEX idx_service_type ON partner_service(service_type);
CREATE INDEX idx_service_labels ON partner_service USING GIN(labels);
CREATE INDEX idx_service_tags ON partner_service USING GIN(tags);
CREATE INDEX idx_service_created_at ON partner_service(created_at);

-- Comments
COMMENT ON TABLE partner_service IS 'Services offered by partners with JSONB metadata support';
COMMENT ON COLUMN partner_service.service_code IS 'Unique service code within partner scope';

-- ============================================
-- Service Pricing Table
-- ============================================
CREATE TABLE service_pricing (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    service_id UUID NOT NULL REFERENCES partner_service(id) ON DELETE CASCADE,
    pricing_model VARCHAR(50) NOT NULL,
    currency VARCHAR(10) NOT NULL DEFAULT 'INR',
    amount DECIMAL(10,2) NOT NULL,
    billing_cycle VARCHAR(30),
    
    -- Audit fields
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Constraints
    CONSTRAINT chk_pricing_model CHECK (pricing_model IN ('FREE', 'SUBSCRIPTION', 'PER_USE', 'TIERED', 'FREEMIUM')),
    CONSTRAINT chk_billing_cycle CHECK (billing_cycle IN ('MONTHLY', 'YEARLY', 'QUARTERLY', 'WEEKLY', 'ONE_TIME', 'DAILY')),
    CONSTRAINT chk_amount_positive CHECK (amount >= 0)
);

-- Indexes for service_pricing table
CREATE INDEX idx_service_pricing_service_id ON service_pricing(service_id);
CREATE INDEX idx_service_pricing_model ON service_pricing(pricing_model);

-- Comments
COMMENT ON TABLE service_pricing IS 'Pricing models for services';
COMMENT ON COLUMN service_pricing.amount IS 'Price amount in specified currency';

-- ============================================
-- Service Availability Table
-- ============================================
CREATE TABLE service_availability (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    service_id UUID NOT NULL REFERENCES partner_service(id) ON DELETE CASCADE,
    country VARCHAR(50) NOT NULL,
    city VARCHAR(100),
    platform VARCHAR(30) NOT NULL,
    
    -- Audit fields
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Constraints
    CONSTRAINT chk_platform CHECK (platform IN ('APP', 'WEB', 'OFFLINE', 'MOBILE', 'DESKTOP'))
);

-- Create unique index that handles NULL city values
CREATE UNIQUE INDEX idx_service_availability_unique
ON service_availability(service_id, country, COALESCE(city, ''), platform);

-- Indexes for service_availability table
CREATE INDEX idx_service_availability_service_id ON service_availability(service_id);
CREATE INDEX idx_service_availability_country ON service_availability(country);
CREATE INDEX idx_service_availability_city ON service_availability(city);
CREATE INDEX idx_service_availability_platform ON service_availability(platform);

-- Comments
COMMENT ON TABLE service_availability IS 'Geographic and platform availability for services';

-- ============================================
-- Service Contract Table
-- ============================================
CREATE TABLE service_contract (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    service_id UUID NOT NULL REFERENCES partner_service(id) ON DELETE CASCADE,
    contract_start DATE NOT NULL,
    contract_end DATE,
    revenue_share DECIMAL(5,2),
    sla JSONB,
    status VARCHAR(30) NOT NULL DEFAULT 'DRAFT',
    
    -- Audit fields
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Constraints
    CONSTRAINT chk_contract_status CHECK (status IN ('DRAFT', 'ACTIVE', 'EXPIRED', 'TERMINATED', 'SUSPENDED')),
    CONSTRAINT chk_contract_dates CHECK (contract_end IS NULL OR contract_end >= contract_start),
    CONSTRAINT chk_revenue_share CHECK (revenue_share IS NULL OR (revenue_share >= 0 AND revenue_share <= 100))
);

-- Indexes for service_contract table
CREATE INDEX idx_service_contract_service_id ON service_contract(service_id);
CREATE INDEX idx_service_contract_status ON service_contract(status);
CREATE INDEX idx_service_contract_dates ON service_contract(contract_start, contract_end);

-- Comments
COMMENT ON TABLE service_contract IS 'Contract terms and SLAs for services';
COMMENT ON COLUMN service_contract.revenue_share IS 'Revenue share percentage (0-100)';
COMMENT ON COLUMN service_contract.sla IS 'Service Level Agreement details in JSON format';
-- Note: updated_at timestamp is managed by JPA @PreUpdate in Java code


-- ============================================
-- Verification
-- ============================================
SELECT 'Service tables created successfully!' AS status;
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' AND table_name LIKE '%service%'
ORDER BY table_name;

-- Made with Bob

-- ============================================
-- User Entitlement Table
-- ============================================

CREATE TABLE user_entitlement (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id TEXT NOT NULL,
    service_id UUID NOT NULL REFERENCES partner_service(id) ON DELETE CASCADE,
    entitlement_status VARCHAR(30) NOT NULL DEFAULT 'ACTIVE',
    start_date TIMESTAMP NOT NULL,
    end_date TIMESTAMP,
    usage_count INTEGER DEFAULT 0,
    usage_limit INTEGER,
    
    -- Audit fields
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Constraints
    UNIQUE(user_id, service_id),
    CONSTRAINT chk_entitlement_status CHECK (entitlement_status IN ('ACTIVE', 'EXPIRED', 'SUSPENDED', 'CANCELLED')),
    CONSTRAINT chk_entitlement_dates CHECK (end_date IS NULL OR end_date >= start_date),
    CONSTRAINT chk_usage_count CHECK (usage_count >= 0),
    CONSTRAINT chk_usage_limit CHECK (usage_limit IS NULL OR usage_limit > 0)
);

-- Indexes for user_entitlement table
CREATE INDEX idx_user_entitlement_user_id ON user_entitlement(user_id);
CREATE INDEX idx_user_entitlement_service_id ON user_entitlement(service_id);
CREATE INDEX idx_user_entitlement_status ON user_entitlement(entitlement_status);
CREATE INDEX idx_user_entitlement_dates ON user_entitlement(start_date, end_date);
CREATE INDEX idx_user_entitlement_user_status ON user_entitlement(user_id, entitlement_status);

-- Comments
COMMENT ON TABLE user_entitlement IS 'User access entitlements to partner services';
COMMENT ON COLUMN user_entitlement.user_id IS 'Reference to user (external system)';
COMMENT ON COLUMN user_entitlement.usage_count IS 'Number of times service has been used';
COMMENT ON COLUMN user_entitlement.usage_limit IS 'Maximum allowed usage (NULL for unlimited)';

-- Note: updated_at timestamp is managed by JPA @PreUpdate in Java code

-- ============================================
-- Verification
-- ============================================
SELECT 'Entitlement tables created successfully!' AS status;
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' AND table_name = 'user_entitlement';


-- user service tables

-- ===============================================
-- TABLE CREATION SCRIPT
-- ===============================================

CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    user_tier VARCHAR(20) NOT NULL,
    physical_attributes JSONB,
    address JSONB,
    labels JSONB,
    metadata JSONB,
    annotations JSONB,
    links JSONB,
    tags JSONB,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- ===============================================
-- INSERT SCRIPTS FOR PERSONAS (Distributed: GB, US, IN)
-- ===============================================

-- 1. Sarah Chen – GB (London)
INSERT INTO users (
    email, full_name, user_tier, physical_attributes, address, labels, tags, metadata, annotations, links
) VALUES (
    'sarah.chen@sapphirewellness.com',
    'Sarah Chen',
    'PREMIUM',
    '{"gender":"female","heightCm":165,"weightKg":68}'::jsonb,
    '{"city":"London","state":"England","country":"GB","zip":"EC1A1BB"}'::jsonb,
    '{"persona":"weight_watcher"}'::jsonb,
    '["urban","marketing"]'::jsonb,
    '{}',
    '{"subscription":"premium"}',
    '[]'
);

-- 2. Marcus Johnson – US (New York)
INSERT INTO users (
    email, full_name, user_tier, physical_attributes, address, labels, tags, metadata, annotations, links
) VALUES (
    'marcus.johnson@sapphirewellness.com',
    'Marcus Johnson',
    'PREMIUM',
    '{"gender":"male","heightCm":178,"weightKg":80}'::jsonb,
    '{"city":"New York","state":"NY","country":"US","zip":"10001"}'::jsonb,
    '{"persona":"fitness_enthusiast"}'::jsonb,
    '["software_dev","athlete"]'::jsonb,
    '{}',
    '{"analytics":"advanced"}',
    '[]'
);

-- 3. Elena Rodriguez – US (Chicago)
INSERT INTO users (
    email, full_name, user_tier, physical_attributes, address, labels, tags, metadata, annotations, links
) VALUES (
    'elena.rodriguez@sapphirewellness.com',
    'Elena Rodriguez',
    'FREE',
    '{"gender":"female","heightCm":160,"weightKg":70}'::jsonb,
    '{"city":"Chicago","state":"IL","country":"US","zip":"60601"}'::jsonb,
    '{"persona":"busy_professional"}'::jsonb,
    '["finance","stress_management"]'::jsonb,
    '{}',
    '{}',
    '[]'
);

-- 4. David Kim – GB (Manchester)
INSERT INTO users (
    email, full_name, user_tier, physical_attributes, address, labels, tags, metadata, annotations, links
) VALUES (
    'david.kim@sapphirewellness.com',
    'David Kim',
    'FREE',
    '{"gender":"male","heightCm":170,"weightKg":85}'::jsonb,
    '{"city":"Manchester","state":"England","country":"GB","zip":"M11AE"}'::jsonb,
    '{"persona":"chronic_condition_manager"}'::jsonb,
    '["diabetes","hypertension"]'::jsonb,
    '{}',
    '{}',
    '[]'
);

-- 5. Maya Patel – IN (Mumbai)
INSERT INTO users (
    email, full_name, user_tier, physical_attributes, address, labels, tags, metadata, annotations, links
) VALUES (
    'maya.patel@sapphirewellness.com',
    'Maya Patel',
    'FREE',
    '{"gender":"female","heightCm":162,"weightKg":55}'::jsonb,
    '{"city":"Mumbai","state":"Maharashtra","country":"IN","zip":"400001"}'::jsonb,
    '{"persona":"wellness_explorer"}'::jsonb,
    '["yoga","fitness","experiments"]'::jsonb,
    '{}',
    '{}',
    '[]'
);

-- 6. Margaret Thompson – US (Boston)
INSERT INTO users (
    email, full_name, user_tier, physical_attributes, address, labels, tags, metadata, annotations, links
) VALUES (
    'margaret.thompson@sapphirewellness.com',
    'Margaret Thompson',
    'FREE',
    '{"gender":"female","heightCm":155,"weightKg":60}'::jsonb,
    '{"city":"Boston","state":"MA","country":"US","zip":"02108"}'::jsonb,
    '{"persona":"elder_user"}'::jsonb,
    '["caregiver_access"]'::jsonb,
    '{}',
    '{}',
    '[]'
);

-- Made with Bob

-- Create partner_webhook table to track webhook registrations
CREATE TABLE partner_webhook (
    partner_id VARCHAR(255) NOT NULL,
    workflow_id VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (partner_id, workflow_id)
);

-- Create index for better query performance
CREATE INDEX idx_partner_webhook_workflow_id ON partner_webhook(workflow_id);
CREATE INDEX idx_partner_webhook_created_at ON partner_webhook(created_at);

-- Create service_webhook table
CREATE TABLE service_webhook (
    service_id VARCHAR(255) NOT NULL,
    workflow_id VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL,
    PRIMARY KEY (service_id, workflow_id)
);

-- Create index on workflow_id for faster lookups
CREATE INDEX idx_service_webhook_workflow_id ON service_webhook(workflow_id);
CREATE INDEX idx_service_webhook_created_at ON partner_webhook(created_at);


-- ===============================================
-- USER WELLNESS SUMMARY TABLE
-- ===============================================

CREATE TABLE IF NOT EXISTS user_wellness_summary (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    profile_summary TEXT NOT NULL,
    data_summary TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION update_user_wellness_summary_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_user_wellness_summary_updated_at
BEFORE UPDATE ON user_wellness_summary
FOR EACH ROW
EXECUTE FUNCTION update_user_wellness_summary_updated_at();

-- ===============================================
-- ALERTS TABLE CREATION
-- ===============================================

CREATE TABLE IF NOT EXISTS user_alerts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    metric_name VARCHAR(255) NOT NULL,
    metric_type VARCHAR(100) NOT NULL,
    alert_message TEXT NOT NULL,
    labels JSONB,
    metadata JSONB,
    annotations JSONB,
    links JSONB,
    tags JSONB,
    created_at TIMESTAMP DEFAULT NOW()
);

-- ===============================================
-- USER PARTNER SERVICES SUBSCRIPTIONS TABLE
-- ===============================================

CREATE TABLE IF NOT EXISTS user_partner_services_subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    partner_service_id UUID NOT NULL,
    association_context JSONB,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION update_subscription_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_subscription_updated_at
BEFORE UPDATE ON user_partner_services_subscriptions
FOR EACH ROW
EXECUTE FUNCTION update_subscription_updated_at();

-- ===============================================
-- WELLNESS SUMMARY DATA INSERTS
-- ===============================================

-- Sarah Chen
INSERT INTO user_wellness_summary (user_id, profile_summary, data_summary, created_at, updated_at)
SELECT id, 
       'Overall, the profile indicates a highly active, normal individual.',
       'The user shows a active lifestyle with good daily movement with approximately 10398 steps per day and regular walking and exercise. Blood oxygen at 96.9 percent indicates normal oxygen saturation. An average blood pressure of 119/79 indicates optimal blood pressure. Fasting glucose of 85 and random glucose of 114 place the user in the normal range. A pulse rate around 79 suggests a normal resting heart rate.',
       NOW(),
       NOW()
FROM users WHERE email = 'sarah.chen@sapphirewellness.com';

-- Marcus Johnson
INSERT INTO user_wellness_summary (user_id, profile_summary, data_summary, created_at, updated_at)
SELECT id,
       'Overall, the profile indicates a highly active, normal individual.',
       'The user shows a highly active lifestyle with significant daily movement with approximately 15205 steps per day and running and regular exercise. Blood oxygen at 97.4 percent indicates excellent oxygen saturation. An average blood pressure of 118/77 indicates optimal blood pressure. Fasting glucose of 96 and random glucose of 136 place the user in the normal range. A pulse rate around 84 suggests a moderately elevated resting heart rate.',
       NOW(),
       NOW()
FROM users WHERE email = 'marcus.johnson@sapphirewellness.com';

-- Elena Rodriguez
INSERT INTO user_wellness_summary (user_id, profile_summary, data_summary, created_at, updated_at)
SELECT id,
       'Overall, the profile indicates a moderately active, normal individual.',
       'The user shows a moderately active lifestyle with approximately 7728 steps per day and moderate daily walking. Blood oxygen at 96.7 percent indicates normal oxygen saturation. An average blood pressure of 118/77 indicates optimal blood pressure. Fasting glucose of 96 and random glucose of 129 place the user in the normal range. A pulse rate around 75 suggests a normal resting heart rate.',
       NOW(),
       NOW()
FROM users WHERE email = 'elena.rodriguez@sapphirewellness.com';

-- David Kim
INSERT INTO user_wellness_summary (user_id, profile_summary, data_summary, created_at, updated_at)
SELECT id,
       'Overall, the profile indicates a minimally active, prediabetic, with mildly low oxygen saturation individual.',
       'The user shows a somewhat sedentary lifestyle with limited activity with approximately 6652 steps per day and light walking. Blood oxygen at 94.1 percent indicates slightly lower than ideal oxygen saturation. An average blood pressure of 119/77 indicates optimal blood pressure. Fasting glucose of 104 and random glucose of 140 place the user in the prediabetic range. A pulse rate around 75 suggests a normal resting heart rate.',
       NOW(),
       NOW()
FROM users WHERE email = 'david.kim@sapphirewellness.com';

-- Maya Patel
INSERT INTO user_wellness_summary (user_id, profile_summary, data_summary, created_at, updated_at)
SELECT id,
       'Overall, the profile indicates a highly active, normal individual.',
       'The user shows a active lifestyle with good daily movement with approximately 11505 steps per day and regular walking and exercise. Blood oxygen at 95.1 percent indicates normal oxygen saturation. An average blood pressure of 120/77 indicates normal to slightly elevated blood pressure. Fasting glucose of 98 and random glucose of 137 place the user in the normal range. A pulse rate around 79 suggests a normal resting heart rate.',
       NOW(),
       NOW()
FROM users WHERE email = 'maya.patel@sapphirewellness.com';

-- Margaret Thompson
INSERT INTO user_wellness_summary (user_id, profile_summary, data_summary, created_at, updated_at)
SELECT id,
       'Overall, the profile indicates a minimally active, prediabetic individual.',
       'The user shows a somewhat sedentary lifestyle with limited activity with approximately 5200 steps per day and light walking. Blood oxygen at 95.6 percent indicates normal oxygen saturation. An average blood pressure of 114/79 indicates optimal blood pressure. Fasting glucose of 104 and random glucose of 142 place the user in the prediabetic range. A pulse rate around 74 suggests a normal resting heart rate.',
       NOW(),
       NOW()
FROM users WHERE email = 'margaret.thompson@sapphirewellness.com';


---- Partner Service Table ALTER----
-- Add tsvector column with weighted content for full-text search
-- Weight A (1.0): name - highest priority
-- Weight B (0.4): category, service_type - high priority
-- Weight C (0.2): description - medium priority
-- Weight D (0.1): labels, tags, annotations, links - low priority

ALTER TABLE partner_service 
ADD COLUMN search_vector tsvector 
GENERATED ALWAYS AS (
    setweight(to_tsvector('english', coalesce(name, '')), 'A') ||
    setweight(to_tsvector('english', coalesce(category, '')), 'B') ||
    setweight(to_tsvector('english', coalesce(service_type, '')), 'B') ||
    setweight(to_tsvector('english', coalesce(description, '')), 'C') ||
    setweight(to_tsvector('english', coalesce(labels::text, '')), 'D') ||
    setweight(to_tsvector('english', coalesce(tags::text, '')), 'D') ||
    setweight(to_tsvector('english', coalesce(annotations::text, '')), 'D') ||
    setweight(to_tsvector('english', coalesce(links::text, '')), 'D')
) STORED;

-- Create GIN index for fast full-text searching
CREATE INDEX idx_partner_service_search 
ON partner_service 
USING GIN (search_vector);

-- Create additional indexes for common filters (optional but recommended)
CREATE INDEX idx_partner_service_status ON partner_service(status);
CREATE INDEX idx_partner_service_category ON partner_service(category);
CREATE INDEX idx_partner_service_service_type ON partner_service(service_type);

-- Add comment for documentation
COMMENT ON COLUMN partner_service.search_vector IS 'Full-text search vector with weighted content from name, category, service_type, description, and metadata fields';
-----------------------------------------------
-- Create Vector Embedding column for semantic search (optional but recommended)
ALTER TABLE partner_service ADD COLUMN embedding vector(1536);

-- HNSW index for fast vector similarity search (recommended for production)
-- Uses cosine distance for similarity
CREATE INDEX IF NOT EXISTS idx_partner_service_embedding_hnsw ON partner_service 
USING hnsw (embedding vector_cosine_ops)
WITH (m = 16, ef_construction = 64);

-- Alternative: IVFFlat index (faster to build, slower queries)
-- Uncomment if you prefer IVFFlat over HNSW
-- CREATE INDEX IF NOT EXISTS idx_partner_service_embedding_ivfflat ON partner_service 
-- USING ivfflat (embedding vector_cosine_ops) 
-- WITH (lists = 100);


-- ===============================================
-- USER RECOMMENDATIONS TABLE
-- ===============================================

CREATE TABLE IF NOT EXISTS user_recommendations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    partner_service_id UUID NOT NULL,
    relevance_score INTEGER,
    labels JSONB,
    tags JSONB,
    annotations JSONB,
    spec JSONB,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION update_user_recommendations_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_user_recommendations_updated_at
BEFORE UPDATE ON user_recommendations
FOR EACH ROW
EXECUTE FUNCTION update_user_recommendations_updated_at();
