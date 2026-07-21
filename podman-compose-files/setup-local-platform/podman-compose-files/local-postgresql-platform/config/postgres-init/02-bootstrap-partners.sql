-- ============================================
-- Bootstrap Partners Data for Sapphire B2B Platform
-- ============================================
-- This script populates the database with sample partners
-- Run this after 01-sapphire-db.sql

\c sapphire

-- ============================================
-- PARTNERS DATA
-- ============================================

-- Partner 1: HealthFirst Medical Center (Hospital - New York)
WITH partner_insert AS (
    INSERT INTO partner (
        partner_code, name, partner_type, status, onboarding_date,
        country, timezone, contact_email, contact_phone,
        labels, annotations, tags, links,
        created_by, updated_by
    ) VALUES (
        'HOSP-HEALTHFIRST-NY',
        'HealthFirst Medical Center',
        'CLINIC',
        'ACTIVE',
        '2025-01-15 10:00:00',
        'US',
        'America/New_York',
        'contact@healthfirst.com',
        '+1-212-555-0101',
        '{"tier": "platinum", "region": "northeast", "rating": "4.8"}',
        '{"io.sapphire.partner.onboardedBy": "sales-team-1", "io.sapphire.partner.accountManager": "john.smith@sapphire.com"}',
        '["hospital", "emergency-care", "diagnostics", "preventive-care"]',
        '[{"rel": "website", "href": "https://www.healthfirst.com"}, {"rel": "support", "href": "https://support.healthfirst.com"}]',
        'system@sapphire.com',
        'system@sapphire.com'
    ) RETURNING id
)
-- Partner 1 Addresses
INSERT INTO partner_address (partner_id, address_type, line1, line2, city, state, country, postal_code)
SELECT id, 'REGISTERED', '123 Medical Plaza', 'Suite 500', 'New York', 'NY', 'United States', '10001' FROM partner_insert
UNION ALL
SELECT id, 'OPERATIONAL', '123 Medical Plaza', 'Emergency Wing', 'New York', 'NY', 'United States', '10001' FROM partner_insert;

-- Partner 1 KYC Documents
INSERT INTO partner_kyc (partner_id, document_type, document_number, document_url, verification_status, verified_at, verified_by)
SELECT id, 'TAX_ID', '12-3456789', 'https://docs.sapphire.com/healthfirst-tax.pdf', 'VERIFIED', '2025-01-20 14:30:00'::timestamp, 'kyc-team@sapphire.com'
FROM partner WHERE partner_code = 'HOSP-HEALTHFIRST-NY'
UNION ALL
SELECT id, 'BUSINESS_LICENSE', 'NY-MED-2024-001', 'https://docs.sapphire.com/healthfirst-license.pdf', 'VERIFIED', '2025-01-20 14:30:00'::timestamp, 'kyc-team@sapphire.com'
FROM partner WHERE partner_code = 'HOSP-HEALTHFIRST-NY';

-- Partner 2: WellCare Pharmacy (Los Angeles)
WITH partner_insert AS (
    INSERT INTO partner (
        partner_code, name, partner_type, status, onboarding_date,
        country, timezone, contact_email, contact_phone,
        labels, annotations, tags, links,
        created_by, updated_by
    ) VALUES (
        'PHARM-WELLCARE-LA',
        'WellCare Pharmacy',
        'PHARMACY',
        'ACTIVE',
        '2025-02-01 09:00:00',
        'US',
        'America/Los_Angeles',
        'info@wellcarepharmacy.com',
        '+1-310-555-0202',
        '{"tier": "gold", "region": "west-coast", "rating": "4.6"}',
        '{"io.sapphire.partner.onboardedBy": "sales-team-2", "io.sapphire.partner.accountManager": "sarah.jones@sapphire.com"}',
        '["pharmacy", "prescriptions", "vaccinations", "health-products"]',
        '[{"rel": "website", "href": "https://www.wellcarepharmacy.com"}, {"rel": "online-store", "href": "https://shop.wellcarepharmacy.com"}]',
        'system@sapphire.com',
        'system@sapphire.com'
    ) RETURNING id
)
INSERT INTO partner_address (partner_id, address_type, line1, line2, city, state, country, postal_code)
SELECT id, 'REGISTERED', '456 Wellness Blvd', NULL, 'Los Angeles', 'CA', 'United States', '90001' FROM partner_insert
UNION ALL
SELECT id, 'OPERATIONAL', '456 Wellness Blvd', 'Store Front', 'Los Angeles', 'CA', 'United States', '90001' FROM partner_insert;

INSERT INTO partner_kyc (partner_id, document_type, document_number, document_url, verification_status, verified_at, verified_by)
SELECT id, 'TAX_ID', '98-7654321', 'https://docs.sapphire.com/wellcare-tax.pdf', 'VERIFIED', '2025-02-05 11:00:00'::timestamp, 'kyc-team@sapphire.com'
FROM partner WHERE partner_code = 'PHARM-WELLCARE-LA'
UNION ALL
SELECT id, 'BUSINESS_LICENSE', 'CA-PHARM-2024-789', 'https://docs.sapphire.com/wellcare-license.pdf', 'VERIFIED', '2025-02-05 11:00:00'::timestamp, 'kyc-team@sapphire.com'
FROM partner WHERE partner_code = 'PHARM-WELLCARE-LA';

-- Partner 3: FitLife Gym & Wellness (Chicago)
WITH partner_insert AS (
    INSERT INTO partner (
        partner_code, name, partner_type, status, onboarding_date,
        country, timezone, contact_email, contact_phone,
        labels, annotations, tags, links,
        created_by, updated_by
    ) VALUES (
        'GYM-FITLIFE-CHI',
        'FitLife Gym & Wellness',
        'GYM',
        'ACTIVE',
        '2025-01-20 08:00:00',
        'US',
        'America/Chicago',
        'contact@fitlifegym.com',
        '+1-312-555-0303',
        '{"tier": "platinum", "region": "midwest", "rating": "4.9"}',
        '{"io.sapphire.partner.onboardedBy": "sales-team-3", "io.sapphire.partner.accountManager": "mike.wilson@sapphire.com"}',
        '["fitness", "gym", "personal-training", "wellness", "yoga"]',
        '[{"rel": "website", "href": "https://www.fitlifegym.com"}, {"rel": "booking", "href": "https://book.fitlifegym.com"}]',
        'system@sapphire.com',
        'system@sapphire.com'
    ) RETURNING id
)
INSERT INTO partner_address (partner_id, address_type, line1, line2, city, state, country, postal_code)
SELECT id, 'REGISTERED', '789 Fitness Ave', 'Floor 2', 'Chicago', 'IL', 'United States', '60601' FROM partner_insert
UNION ALL
SELECT id, 'OPERATIONAL', '789 Fitness Ave', 'Main Gym Floor', 'Chicago', 'IL', 'United States', '60601' FROM partner_insert;

INSERT INTO partner_kyc (partner_id, document_type, document_number, document_url, verification_status, verified_at, verified_by)
SELECT id, 'TAX_ID', '45-6789012', 'https://docs.sapphire.com/fitlife-tax.pdf', 'VERIFIED', '2025-01-25 10:00:00'::timestamp, 'kyc-team@sapphire.com'
FROM partner WHERE partner_code = 'GYM-FITLIFE-CHI'
UNION ALL
SELECT id, 'BUSINESS_LICENSE', 'IL-GYM-2024-456', 'https://docs.sapphire.com/fitlife-license.pdf', 'VERIFIED', '2025-01-25 10:00:00'::timestamp, 'kyc-team@sapphire.com'
FROM partner WHERE partner_code = 'GYM-FITLIFE-CHI';

-- Partner 4: MindfulHealth Therapy (Boston)
WITH partner_insert AS (
    INSERT INTO partner (
        partner_code, name, partner_type, status, onboarding_date,
        country, timezone, contact_email, contact_phone,
        labels, annotations, tags, links,
        created_by, updated_by
    ) VALUES (
        'CLINIC-MINDFUL-BOS',
        'MindfulHealth Therapy',
        'CLINIC',
        'ACTIVE',
        '2025-02-10 10:30:00',
        'US',
        'America/New_York',
        'therapy@mindfulhealth.com',
        '+1-617-555-0404',
        '{"tier": "gold", "region": "northeast", "rating": "4.7", "specialty": "mental-health"}',
        '{"io.sapphire.partner.onboardedBy": "sales-team-1", "io.sapphire.partner.accountManager": "emily.brown@sapphire.com"}',
        '["mental-health", "therapy", "counseling", "wellness"]',
        '[{"rel": "website", "href": "https://www.mindfulhealth.com"}, {"rel": "telehealth", "href": "https://virtual.mindfulhealth.com"}]',
        'system@sapphire.com',
        'system@sapphire.com'
    ) RETURNING id
)
INSERT INTO partner_address (partner_id, address_type, line1, line2, city, state, country, postal_code)
SELECT id, 'REGISTERED', '321 Wellness St', 'Suite 200', 'Boston', 'MA', 'United States', '02101' FROM partner_insert
UNION ALL
SELECT id, 'OPERATIONAL', '321 Wellness St', 'Suite 200', 'Boston', 'MA', 'United States', '02101' FROM partner_insert;

INSERT INTO partner_kyc (partner_id, document_type, document_number, document_url, verification_status, verified_at, verified_by)
SELECT id, 'TAX_ID', '78-9012345', 'https://docs.sapphire.com/mindful-tax.pdf', 'VERIFIED', '2025-02-12 15:00:00'::timestamp, 'kyc-team@sapphire.com'
FROM partner WHERE partner_code = 'CLINIC-MINDFUL-BOS'
UNION ALL
SELECT id, 'BUSINESS_LICENSE', 'MA-CLINIC-2024-123', 'https://docs.sapphire.com/mindful-license.pdf', 'VERIFIED', '2025-02-12 15:00:00'::timestamp, 'kyc-team@sapphire.com'
FROM partner WHERE partner_code = 'CLINIC-MINDFUL-BOS';

-- Partner 5: NutriCare Dietetics (Seattle)
WITH partner_insert AS (
    INSERT INTO partner (
        partner_code, name, partner_type, status, onboarding_date,
        country, timezone, contact_email, contact_phone,
        labels, annotations, tags, links,
        created_by, updated_by
    ) VALUES (
        'CLINIC-NUTRICARE-SEA',
        'NutriCare Dietetics',
        'CLINIC',
        'SUBMITTED',
        NULL,
        'US',
        'America/Los_Angeles',
        'info@nutricare.com',
        '+1-206-555-0505',
        '{"tier": "silver", "region": "northwest", "rating": "4.5"}',
        '{"io.sapphire.partner.onboardedBy": "sales-team-2", "io.sapphire.partner.accountManager": "david.lee@sapphire.com"}',
        '["nutrition", "dietetics", "wellness", "meal-planning"]',
        '[{"rel": "website", "href": "https://www.nutricare.com"}]',
        'system@sapphire.com',
        'system@sapphire.com'
    ) RETURNING id
)
INSERT INTO partner_address (partner_id, address_type, line1, line2, city, state, country, postal_code)
SELECT id, 'REGISTERED', '654 Health Way', NULL, 'Seattle', 'WA', 'United States', '98101' FROM partner_insert;

INSERT INTO partner_kyc (partner_id, document_type, document_number, document_url, verification_status)
SELECT id, 'TAX_ID', '23-4567890', 'https://docs.sapphire.com/nutricare-tax.pdf', 'PENDING'
FROM partner WHERE partner_code = 'CLINIC-NUTRICARE-SEA'
UNION ALL
SELECT id, 'BUSINESS_LICENSE', 'WA-CLINIC-2024-789', 'https://docs.sapphire.com/nutricare-license.pdf', 'PENDING'
FROM partner WHERE partner_code = 'CLINIC-NUTRICARE-SEA';

-- Partner 6: CarePlus Urgent Care (Miami)
WITH partner_insert AS (
    INSERT INTO partner (
        partner_code, name, partner_type, status, onboarding_date,
        country, timezone, contact_email, contact_phone,
        labels, annotations, tags, links,
        created_by, updated_by
    ) VALUES (
        'CLINIC-CAREPLUS-MIA',
        'CarePlus Urgent Care',
        'CLINIC',
        'ACTIVE',
        '2025-01-10 12:00:00',
        'US',
        'America/New_York',
        'urgent@careplus.com',
        '+1-305-555-0606',
        '{"tier": "gold", "region": "southeast", "rating": "4.4"}',
        '{"io.sapphire.partner.onboardedBy": "sales-team-3", "io.sapphire.partner.accountManager": "lisa.garcia@sapphire.com"}',
        '["urgent-care", "emergency", "diagnostics", "walk-in"]',
        '[{"rel": "website", "href": "https://www.careplus.com"}, {"rel": "locations", "href": "https://locations.careplus.com"}]',
        'system@sapphire.com',
        'system@sapphire.com'
    ) RETURNING id
)
INSERT INTO partner_address (partner_id, address_type, line1, line2, city, state, country, postal_code)
SELECT id, 'REGISTERED', '987 Emergency Rd', 'Building A', 'Miami', 'FL', 'United States', '33101' FROM partner_insert
UNION ALL
SELECT id, 'OPERATIONAL', '987 Emergency Rd', 'Walk-in Clinic', 'Miami', 'FL', 'United States', '33101' FROM partner_insert;

INSERT INTO partner_kyc (partner_id, document_type, document_number, document_url, verification_status, verified_at, verified_by)
SELECT id, 'TAX_ID', '56-7890123', 'https://docs.sapphire.com/careplus-tax.pdf', 'VERIFIED', '2025-01-15 09:30:00'::timestamp, 'kyc-team@sapphire.com'
FROM partner WHERE partner_code = 'CLINIC-CAREPLUS-MIA'
UNION ALL
SELECT id, 'BUSINESS_LICENSE', 'FL-URGENT-2024-321', 'https://docs.sapphire.com/careplus-license.pdf', 'VERIFIED', '2025-01-15 09:30:00'::timestamp, 'kyc-team@sapphire.com'
FROM partner WHERE partner_code = 'CLINIC-CAREPLUS-MIA';

-- Partner 7: ANYTIME India (Bangalore - International)
WITH partner_insert AS (
    INSERT INTO partner (
        partner_code, name, partner_type, status, onboarding_date,
        country, timezone, contact_email, contact_phone,
        labels, annotations, tags, links,
        created_by, updated_by
    ) VALUES (
        'GYM-ANYTIME-IND',
        'ANYTIME India',
        'GYM',
        'ACTIVE',
        '2025-02-01 10:00:00',
        'IN',
        'Asia/Kolkata',
        'ops@fitnetindia.in',
        '+91-9876543210',
        '{"tier": "gold", "region": "south-india", "rating": "4.7"}',
        '{"io.sapphire.partner.onboardedBy": "sales-team-3", "io.sapphire.partner.accountManager": "raj.kumar@sapphire.com"}',
        '["fitness", "gym", "yoga", "wellness"]',
        '[{"rel": "website", "href": "https://www.fitnetindia.in"}]',
        'michael.davis@sapphirewellness.com',
        'michael.davis@sapphirewellness.com'
    ) RETURNING id
)
INSERT INTO partner_address (partner_id, address_type, line1, line2, city, state, country, postal_code)
SELECT id, 'REGISTERED', '123 Main Street', 'Suite 100', 'Bangalore', 'Karnataka', 'India', '560001' FROM partner_insert
UNION ALL
SELECT id, 'OPERATIONAL', '456 Gym Road', NULL, 'Bangalore', 'Karnataka', 'India', '560002' FROM partner_insert;

INSERT INTO partner_kyc (partner_id, document_type, document_number, document_url, verification_status)
SELECT id, 'GST', '29ABCDE1234F1Z5', 'https://docs.sapphire.com/fitnet-gst.pdf', 'PENDING'
FROM partner WHERE partner_code = 'GYM-ANYTIME-IND'
UNION ALL
SELECT id, 'PAN', 'ABCDE1234F', 'https://docs.sapphire.com/fitnet-pan.pdf', 'PENDING'
FROM partner WHERE partner_code = 'GYM-ANYTIME-IND';

-- Partner 8: LabCorp Diagnostics (Multiple Locations)
WITH partner_insert AS (
    INSERT INTO partner (
        partner_code, name, partner_type, status, onboarding_date,
        country, timezone, contact_email, contact_phone,
        labels, annotations, tags, links,
        created_by, updated_by
    ) VALUES (
        'LAB-LABCORP-US',
        'LabCorp Diagnostics',
        'LAB',
        'ACTIVE',
        '2024-12-01 08:00:00',
        'US',
        'America/New_York',
        'partners@labcorp.com',
        '+1-800-555-0707',
        '{"tier": "platinum", "region": "national", "rating": "4.8", "network": "nationwide"}',
        '{"io.sapphire.partner.onboardedBy": "enterprise-team", "io.sapphire.partner.accountManager": "james.wilson@sapphire.com"}',
        '["diagnostics", "lab-tests", "blood-work", "pathology", "imaging"]',
        '[{"rel": "website", "href": "https://www.labcorp.com"}, {"rel": "portal", "href": "https://portal.labcorp.com"}]',
        'system@sapphire.com',
        'system@sapphire.com'
    ) RETURNING id
)
INSERT INTO partner_address (partner_id, address_type, line1, line2, city, state, country, postal_code)
SELECT id, 'REGISTERED', '1 LabCorp Way', 'Corporate HQ', 'Burlington', 'NC', 'United States', '27215' FROM partner_insert
UNION ALL
SELECT id, 'OPERATIONAL', '500 Test Center Blvd', NULL, 'New York', 'NY', 'United States', '10002' FROM partner_insert;

INSERT INTO partner_kyc (partner_id, document_type, document_number, document_url, verification_status, verified_at, verified_by)
SELECT id, 'TAX_ID', '12-9876543', 'https://docs.sapphire.com/labcorp-tax.pdf', 'VERIFIED', '2024-12-05 10:00:00'::timestamp, 'kyc-team@sapphire.com'
FROM partner WHERE partner_code = 'LAB-LABCORP-US'
UNION ALL
SELECT id, 'BUSINESS_LICENSE', 'US-LAB-2024-001', 'https://docs.sapphire.com/labcorp-license.pdf', 'VERIFIED', '2024-12-05 10:00:00'::timestamp, 'kyc-team@sapphire.com'
FROM partner WHERE partner_code = 'LAB-LABCORP-US';

-- Verification
SELECT 'Partners data loaded successfully!' AS status;
SELECT COUNT(*) as partner_count FROM partner;
SELECT COUNT(*) as address_count FROM partner_address;
SELECT COUNT(*) as kyc_count FROM partner_kyc;

-- Made with Bob
