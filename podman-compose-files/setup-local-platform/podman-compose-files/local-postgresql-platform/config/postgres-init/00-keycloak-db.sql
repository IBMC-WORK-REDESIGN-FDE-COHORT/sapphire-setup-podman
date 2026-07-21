-- Create Keycloak database
-- This script runs before other initialization scripts (00- prefix ensures it runs first)
-- Note: This script runs in the context of POSTGRES_DB (myapp_db by default)
-- We need to connect to the postgres database to create new databases

-- Switch to postgres database and create keycloak_db
\c postgres

-- Create the keycloak database if it doesn't exist
SELECT 'CREATE DATABASE keycloak_db'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'keycloak_db')\gexec

-- Grant all privileges to the admin user on keycloak database
GRANT ALL PRIVILEGES ON DATABASE keycloak_db TO admin;

-- Log completion
DO $$
BEGIN
    RAISE NOTICE 'Keycloak database created successfully!';
END $$;

-- Made with Bob
