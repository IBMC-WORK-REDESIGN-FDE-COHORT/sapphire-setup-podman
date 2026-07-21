# Bootstrap Data Setup for Sapphire FitConnect
---

## Table of Contents

- [Introduction](#introduction)
- [Overview](#overview)
- [Prerequisites](#prerequisites)
- [Bootstrap Architecture](#bootstrap-architecture)
  - [K6 Bootstrap Service](#k6-bootstrap-service)
  - [File Writer Server](#file-writer-server)
- [Bootstrap Data Specifications](#bootstrap-data-specifications)
  - [User Profiles](#user-profiles)
  - [Health Metrics Types](#health-metrics-types)
  - [Time Period and Intervals](#time-period-and-intervals)
- [Deployment Process](#deployment-process)
  - [Navigate to Bootstrap Directory](#navigate-to-bootstrap-directory)
  - [Run Bootstrap Process](#run-bootstrap-process)
  - [Monitor Bootstrap Progress](#monitor-bootstrap-progress)
- [Generated Data](#generated-data)
  - [Metric Categories](#metric-categories)
  - [Data Volume](#data-volume)
  - [Output Files](#output-files)
- [Verification](#verification)
  - [Check Bootstrap Completion](#check-bootstrap-completion)
  - [Verify Data in Database](#verify-data-in-database)
  - [Verify Data in Kafka](#verify-data-in-kafka)
  - [Verify Request Files](#verify-request-files)
- [Configuration](#configuration)
  - [Environment Variables](#environment-variables)
  - [Customizing Bootstrap Parameters](#customizing-bootstrap-parameters)
- [Troubleshooting](#troubleshooting)
  - [Authentication Failures](#authentication-failures)
  - [API Connection Issues](#api-connection-issues)
  - [File Writer Errors](#file-writer-errors)
  - [Incomplete Data Generation](#incomplete-data-generation)
- [Cleanup](#cleanup)
- [Next Steps](#next-steps)

---

## Introduction

This guide covers the data bootstrapping process for Sapphire FitConnect, which populates the system with realistic health metrics data for development and testing purposes. The bootstrap process generates historical health data for multiple user profiles, simulating real-world usage patterns over a specified time period.

The bootstrapping system uses K6 (a load testing tool) to generate and ingest health metrics through the Event Ingestion API, while simultaneously capturing request payloads for reference and debugging. This ensures the development environment has sufficient data to test analytics, recommendations, visualizations, and other data-dependent features.

---

## Overview

The bootstrap process accomplishes the following:

1. **Authenticates users** via Keycloak using OAuth2 client credentials flow
2. **Generates realistic health metrics** for multiple user profiles over a 7-day period
3. **Ingests metrics** through the Event Ingestion API, which publishes to Kafka
4. **Captures request payloads** as JSON files for reference and debugging
5. **Simulates realistic patterns** with appropriate intervals for different metric types

**Key Features:**
- Multiple user profiles with different activity levels
- Six metric types: heart rate, activity (steps), blood pressure, sleep, SpO2, and glucose
- Realistic time intervals matching typical device measurement frequencies
- Batch processing with configurable batch sizes
- Request payload capture for debugging and analysis

---

## Prerequisites

Before running the bootstrap process, ensure:

1. **All Platform Services Running:**
   - PostgreSQL (database storage)
   - Keycloak (authentication)
   - Kafka ecosystem (event streaming)
   - Kafka Connect (data persistence)

2. **All Application Services Running:**
   - Event Ingestion API (port 8000)
   - Other Sapphire FitConnect services

3. **Network Configuration:**
   - `sapphire-fitconnect-network` active
   - All services connected to the network

4. **Verify Services:**
   ```bash
   # Check Event Ingestion API
   curl http://localhost:8000/v1/health
   
   # Check Keycloak
   curl http://localhost:8080/health
   
   # Check Kafka
   podman exec kafka kafka-topics --bootstrap-server localhost:9092 --list
   ```

---

## Bootstrap Architecture

### K6 Bootstrap Service
---

**Container:** `k6-bootstrap`  
**Image:** `grafana/k6:latest`  
**Purpose:** Load testing tool used to generate and ingest health metrics

**Functionality:**
- Executes the `bootstrap-metrics.js` script
- Authenticates users via Keycloak OAuth2
- Generates health metrics for multiple users over 7 days
- Sends metrics to Event Ingestion API in batches
- Captures request payloads via File Writer Server
- Runs once and exits upon completion

**Configuration:**
- Depends on File Writer Server (must start first)
- Mounts `bootstrap-metrics.js` script
- Uses environment variables for service URLs and credentials

### File Writer Server
---

**Container:** `k6-file-writer`  
**Image:** `node:18-alpine`  
**Port:** `3001`  
**Purpose:** HTTP server that captures and saves request payloads as JSON files

**Functionality:**
- Provides `/save` endpoint for receiving request data
- Writes JSON files to `request-jsons/` directory
- Enables CORS for cross-origin requests
- Logs each saved file for monitoring

**Output:**
- Creates `request-jsons/` directory
- Saves one JSON file per API request
- Files named with timestamp and metric type

---

## Bootstrap Data Specifications

### User Profiles
---

The bootstrap process generates data for multiple user profiles, each with unique characteristics:

| User | Email | Device | Activity Level | Base Steps |
| ---- | ----- | ------ | -------------- | ---------- |
| Sarah Chen | sarah.chen@sapphirewellness.com | Fitbit Aria Air (Smart Scale) | Moderate | 8,000 |
| Marcus Johnson | marcus.johnson@sapphirewellness.com | Apple Watch Series 9 | High | 12,000 |
| Additional users | (configured in bootstrap-metrics.js) | Various devices | Varied | Varied |

**User Attributes:**
- Email and password for authentication
- First and last name
- Device ID, type, manufacturer, and model
- Base activity level (steps per day)
- Activity level classification (sedentary, moderate, high)

### Health Metrics Types
---

Six types of health metrics are generated with realistic patterns:

| Metric Type | Measurement Interval | Typical Range | Device Source |
| ----------- | -------------------- | ------------- | ------------- |
| **Heart Rate** | Every 30 minutes | 60-100 bpm (resting), 120-180 bpm (active) | Smartwatch, Fitness Tracker |
| **Activity (Steps)** | Every 1 hour | Cumulative daily steps | Smartwatch, Fitness Tracker |
| **Blood Pressure** | Once per day | Systolic: 110-130, Diastolic: 70-85 | Blood Pressure Monitor |
| **Sleep** | Every 4 hours | 6-9 hours per night | Smartwatch, Sleep Tracker |
| **SpO2 (Oxygen)** | Twice per day | 95-100% | Smartwatch, Pulse Oximeter |
| **Glucose** | Twice per day | 70-140 mg/dL | Glucose Monitor |

**Data Characteristics:**
- Realistic value ranges based on medical standards
- Time-appropriate patterns (e.g., higher heart rate during day, sleep at night)
- Variability to simulate real-world measurements
- Cumulative metrics (steps) vs. point-in-time metrics (heart rate)

### Time Period and Intervals
---

**Bootstrap Period:** 7 days (configurable via `BOOTSTRAP_DAYS`)  
**Start Time:** Current time minus 7 days  
**End Time:** Current time

**Measurement Intervals:**
- Heart Rate: Every 30 minutes (48 measurements/day)
- Activity: Every 1 hour (24 measurements/day)
- Blood Pressure: Once per day (1 measurement/day)
- Sleep: Every 4 hours (6 measurements/day)
- SpO2: Twice per day (2 measurements/day)
- Glucose: Twice per day (2 measurements/day)

**Batch Processing:**
- Maximum 50 metrics per API request
- Reduces API load and improves performance
- Maintains data integrity across batches

---

## Deployment Process

### Navigate to Bootstrap Directory
---

```bash
cd sapphire-setup-podman/podman-compose-files/setup-data-bootstrap
```

### Run Bootstrap Process
---

Execute the bootstrap compose file:

```bash
podman-compose -f bootstrap-data-setup.yml up
```

**Note:** Do not use `-d` (detached mode) so you can monitor progress in real-time.

**What happens:**
1. File Writer Server starts and creates `request-jsons/` directory
2. K6 Bootstrap service starts and waits for File Writer
3. K6 authenticates each user via Keycloak
4. K6 generates health metrics for 7-day period
5. K6 sends metrics to Event Ingestion API in batches
6. File Writer captures each request as JSON file
7. Event Ingestion API publishes metrics to Kafka
8. Kafka Connect persists metrics to PostgreSQL
9. K6 completes and exits
10. File Writer remains running (can be stopped manually)

### Monitor Bootstrap Progress
---

**Watch K6 output:**
```
✓ Authentication successful for sarah.chen@sapphirewellness.com
✓ Generated 336 heartrate metrics
✓ Generated 168 activity metrics
✓ Generated 7 bloodpressure metrics
✓ Generated 42 sleep metrics
✓ Generated 14 spo2 metrics
✓ Generated 14 glucose metrics
✓ Batch 1/12 sent successfully (50 metrics)
✓ Batch 2/12 sent successfully (50 metrics)
...
✓ All metrics ingested successfully
```

**Watch File Writer output:**
```
Created directory: request-jsons/
Server listening on port 3001
✓ Saved: metrics-batch-1-1713801234567.json
✓ Saved: metrics-batch-2-1713801234789.json
...
```

---

## Generated Data

### Metric Categories
---

For each user over 7 days:

| Metric Type | Measurements | Total (3 users) |
| ----------- | ------------ | --------------- |
| Heart Rate | ~336 | ~1,008 |
| Activity (Steps) | ~168 | ~504 |
| Blood Pressure | ~7 | ~21 |
| Sleep | ~42 | ~126 |
| SpO2 | ~14 | ~42 |
| Glucose | ~14 | ~42 |
| **Total** | **~581** | **~1,743** |

### Data Volume
---

**Per User:**
- Approximately 581 health metric data points
- Spanning 7 days of historical data
- Covering 6 different metric types

**Total System:**
- Approximately 1,743 data points (3 users)
- Stored in PostgreSQL via Kafka Connect
- Available for analytics and visualization

### Output Files
---

**Location:** `request-jsons/` directory

**File Format:**
```
metrics-batch-<batch-number>-<timestamp>.json
```

**Example:**
```
request-jsons/
├── metrics-batch-1-1713801234567.json
├── metrics-batch-2-1713801234789.json
├── metrics-batch-3-1713801235012.json
...
```

**File Contents:**
```json
{
  "user_id": "sarah.chen@sapphirewellness.com",
  "metrics": [
    {
      "metric_type": "heartrate",
      "value": 72,
      "unit": "bpm",
      "timestamp": "2024-04-15T08:00:00Z",
      "device_id": "fitbit-scale-sc-001",
      "device_type": "smart_scale"
    },
    ...
  ]
}
```

---

## Verification

### Check Bootstrap Completion
---

**K6 should exit with success:**
```bash
podman ps -a | grep k6-bootstrap
```

**Expected status:** `Exited (0)` indicates successful completion

**View K6 logs:**
```bash
podman logs k6-bootstrap
```

### Verify Data in Database
---

**Connect to PostgreSQL:**
```bash
podman exec -it postgres psql -U postgres -d sapphire_db
```

**Check metrics count:**
```sql
SELECT metric_type, COUNT(*) as count 
FROM health_metrics 
GROUP BY metric_type 
ORDER BY count DESC;
```

**Expected output:**
```
 metric_type    | count 
----------------+-------
 heartrate      |  1008
 activity       |   504
 sleep          |   126
 bloodpressure  |    21
 spo2           |    42
 glucose        |    42
```

**Check user data:**
```sql
SELECT user_email, COUNT(*) as metric_count 
FROM health_metrics 
GROUP BY user_email;
```

### Verify Data in Kafka
---

**Check Kafka topics:**
```bash
podman exec kafka kafka-topics --bootstrap-server localhost:9092 --list | grep metrics
```

**Expected topics:**
```
health.metrics.activity
health.metrics.bloodpressure
health.metrics.glucose
health.metrics.heartrate
health.metrics.sleep
health.metrics.spo2
```

**Check message count (example for heartrate):**
```bash
podman exec kafka kafka-run-class kafka.tools.GetOffsetShell \
  --broker-list localhost:9092 \
  --topic health.metrics.heartrate
```

### Verify Request Files
---

**List generated files:**
```bash
ls -lh request-jsons/
```

**Expected output:**
```
total 2.4M
-rw-r--r-- 1 user user 120K Apr 22 14:30 metrics-batch-1-1713801234567.json
-rw-r--r-- 1 user user 118K Apr 22 14:30 metrics-batch-2-1713801234789.json
...
```

**View sample file:**
```bash
cat request-jsons/metrics-batch-1-1713801234567.json | jq '.'
```

---

## Configuration

### Environment Variables
---

The bootstrap process uses the following environment variables (with defaults):

| Variable | Default | Purpose |
| -------- | ------- | ------- |
| `KEYCLOAK_URL` | `http://keycloak:8080/realms/saphhire-ui/protocol/openid-connect/token` | Keycloak token endpoint |
| `KEYCLOAK_CLIENT_ID` | `ingestion-api` | OAuth2 client ID |
| `KEYCLOAK_CLIENT_SECRET` | `Axi3HiHRkBdHLMFilaOVFvtJruYa5T0a` | OAuth2 client secret |
| `API_URL` | `http://sapphire-event-ingestion-api:8000/v1/metrics/ingest` | Event Ingestion API endpoint |
| `FILE_WRITER_URL` | `http://file-writer-server:3001/save` | File Writer Server endpoint |

### Customizing Bootstrap Parameters
---

To modify bootstrap behavior, edit `config/bootstrap-data-init/bootstrap-metrics.js`:

**Change time period:**
```javascript
const BOOTSTRAP_DAYS = 14; // Generate 14 days of data instead of 7
```

**Adjust measurement intervals:**
```javascript
const INTERVALS = {
  heartrate: 15 * 60 * 1000, // Every 15 minutes instead of 30
  activity: 30 * 60 * 1000,  // Every 30 minutes instead of 1 hour
  // ...
};
```

**Modify batch size:**
```javascript
const MAX_METRICS_PER_REQUEST = 100; // 100 metrics per batch instead of 50
```

**Add more users:**
```javascript
const USERS = [
  // ... existing users
  {
    email: 'new.user@sapphirewellness.com',
    password: 'newuser123',
    firstName: 'New',
    lastName: 'User',
    deviceId: 'device-nu-001',
    deviceType: 'smartwatch',
    deviceManufacturer: 'Garmin',
    deviceModel: 'Forerunner 265',
    baseSteps: 10000,
    activityLevel: 'high'
  }
];
```

---

## Troubleshooting

### Authentication Failures
---

**Symptoms:**
- K6 logs show "Authentication failed"
- 401 Unauthorized errors

**Solutions:**
```bash
# Verify Keycloak is running
curl http://localhost:8080/health

# Check client credentials in Keycloak admin console
# http://localhost:8080/admin

# Verify client secret matches in bootstrap-data-setup.yml
```

### API Connection Issues
---

**Symptoms:**
- "Connection refused" errors
- "Service unavailable" messages

**Solutions:**
```bash
# Verify Event Ingestion API is running
podman ps | grep sapphire-event-ingestion-api

# Check API health
curl http://localhost:8000/v1/health

# Verify network connectivity
podman exec k6-bootstrap ping sapphire-event-ingestion-api
```

### File Writer Errors
---

**Symptoms:**
- "Failed to save request" messages
- Missing JSON files in `request-jsons/`

**Solutions:**
```bash
# Check File Writer logs
podman logs k6-file-writer

# Verify File Writer is running
podman ps | grep k6-file-writer

# Check directory permissions
ls -la request-jsons/
```

### Incomplete Data Generation
---

**Symptoms:**
- K6 exits before completing all metrics
- Fewer metrics than expected in database

**Solutions:**
```bash
# Check K6 logs for errors
podman logs k6-bootstrap

# Verify Kafka is accepting messages
podman exec kafka kafka-console-consumer \
  --bootstrap-server localhost:9092 \
  --topic health.metrics.heartrate \
  --from-beginning --max-messages 10

# Check Kafka Connect status
curl http://localhost:8083/connectors
```

---

## Cleanup

After bootstrap completes, clean up the bootstrap containers:

```bash
# Stop and remove bootstrap containers
podman-compose -f bootstrap-data-setup.yml down

# Verify removal
podman ps -a | grep k6
```

**Note:** The `request-jsons/` directory and its contents are preserved for reference.

**To remove request files:**
```bash
rm -rf request-jsons/
```

---

## Next Steps

After successfully bootstrapping data:

1. **Access the UI:**
   - Navigate to http://localhost:5173
   - Login with bootstrapped user credentials
   - View health metrics and visualizations

2. **Test Analytics Features:**
   - View historical trends
   - Check wellness scores
   - Verify recommendation engine

3. **Verify Data Flow:**
   - Check Kafka UI: http://localhost:8080 (Kafka UI port)
   - View PostgreSQL data via PgAdmin
   - Monitor service logs

4. **Begin Development:**
   - Test new features with realistic data
   - Validate analytics algorithms
   - Develop new visualizations

5. **Re-run Bootstrap (if needed):**
   - Clear existing data from database
   - Run bootstrap process again
   - Useful for testing with fresh data

---

**Congratulations!** Your Sapphire FitConnect environment now contains realistic health metrics data spanning 7 days for multiple users, enabling comprehensive testing and development of data-dependent features.
