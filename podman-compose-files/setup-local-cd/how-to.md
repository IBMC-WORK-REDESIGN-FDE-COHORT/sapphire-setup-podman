# Local CD (Continuous Deployment) Setup for Sapphire FitConnect
---

## Table of Contents

- [Introduction](#introduction)
- [Prerequisites](#prerequisites)
- [Application Services Overview](#application-services-overview)
- [Deployment Process](#deployment-process)
  - [Navigate to Deployment Directory](#navigate-to-deployment-directory)
  - [Deploy Application Services](#deploy-application-services)
  - [Verify Deployment](#verify-deployment)
- [Service Details](#service-details)
  - [Sapphire FitConnect UI](#sapphire-fitconnect-ui)
  - [Sapphire BFF API](#sapphire-bff-api)
  - [Sapphire Wellness Partner Service](#sapphire-wellness-partner-service)
  - [Sapphire Event Ingestion API](#sapphire-event-ingestion-api)
  - [Sapphire Charting API](#sapphire-charting-api)
- [Configuration Management](#configuration-management)
- [Health Checks and Monitoring](#health-checks-and-monitoring)
- [Troubleshooting](#troubleshooting)
  - [Service Fails to Start](#service-fails-to-start)
  - [Health Check Failures](#health-check-failures)
  - [Network Connectivity Issues](#network-connectivity-issues)
  - [Image Pull Failures](#image-pull-failures)
- [Service Management](#service-management)
  - [View Running Services](#view-running-services)
  - [View Service Logs](#view-service-logs)
  - [Restart Services](#restart-services)
  - [Stop Services](#stop-services)
- [Next Steps](#next-steps)

---

## Introduction

This guide covers the deployment of Sapphire FitConnect application services using podman-compose. After successfully setting up the platform infrastructure (PostgreSQL, Kafka, Keycloak, etc.) and building container images through the CI pipeline, this step deploys the actual application services that comprise the Sapphire FitConnect digital product.

The deployment uses a single compose file (`local-sapphire-product-setup.yml`) that orchestrates multiple microservices, each with its own configuration, health checks, and network connectivity. All services connect to the `sapphire-fitconnect-network` and pull images from the local registry at `localhost:5001`.

This represents the final deployment phase where the complete Sapphire FitConnect ecosystem becomes operational, enabling end-to-end testing and development workflows.

---

## Prerequisites

Before deploying application services, ensure the following are complete:

1. **Platform Infrastructure Running:**
   - PostgreSQL and PgAdmin
   - Keycloak (authentication/authorization)
   - Kafka ecosystem (broker, Schema Registry, Kafka UI)
   - Kafka Connect
   - Temporal (workflow orchestration)
   - Redis (caching)
   - Unleash (feature flags)

2. **Container Images Built and Pushed:**
   - All service images available in local registry (`localhost:5001`)
   - Verify with: `curl http://localhost:5001/v2/_catalog`

3. **Network Configuration:**
   - `sapphire-fitconnect-network` created and active
   - Verify with: `podman network inspect sapphire-fitconnect-network`

4. **Podman Machine Running:**
   - Sufficient resources allocated (7 CPUs, 21GB memory, 139GB disk)
   - Verify with: `podman machine list`

---

## Application Services Overview

The Sapphire FitConnect application consists of the following microservices:

| Service | Port | Technology | Purpose |
| ------- | ---- | ---------- | ------- |
| **sapphire-fitconnect** | 5173 | React/Vite | Frontend UI application providing user interface for health tracking, partner discovery, and wellness insights |
| **sapphire-bff-api** | 4000 | Node.js | Backend-for-Frontend API aggregating data from multiple services and providing optimized endpoints for the UI |
| **sapphire-wellness-partner-service** | 8085 | Java/Spring Boot | Partner service management including search, recommendations, and partner data operations |
| **sapphire-event-ingestion-api** | 8000 | Python/FastAPI | Event ingestion service for processing health metrics from wearable devices and publishing to Kafka |
| **sapphire-charting-api** | 8089 | Java/Spring Boot | Data visualization service providing charting and analytics capabilities for health metrics |

All services are configured with:
- **Automatic restart** (`restart: unless-stopped`)
- **Health checks** for monitoring service availability
- **Environment-based configuration** via `.env` files
- **Network isolation** within `sapphire-fitconnect-network`

---

## Deployment Process

### Navigate to Deployment Directory
---

Change to the directory containing the deployment compose file:

```bash
cd sapphire-setup-podman/podman-compose-files/setup-local-cd/podman-compose-files
```

### Deploy Application Services
---

Execute the podman-compose command to deploy all application services:

```bash
podman-compose -f local-sapphire-product-setup.yml up -d
```

**What this command does:**
- Reads the `local-sapphire-product-setup.yml` compose file
- Pulls images from the local registry (`localhost:5001`)
- Creates containers for each service with specified configurations
- Attaches all containers to `sapphire-fitconnect-network`
- Starts services in detached mode (`-d`)
- Applies health checks and restart policies

**Expected output:**
```
podman-compose version: 1.5.0
['podman', '--version', '']
using podman version: 5.8.1
** excluding:  set()
['podman', 'network', 'inspect', 'sapphire-fitconnect-network']
podman create --name=sapphire-fitconnect ...
podman create --name=sapphire-bff-api ...
podman create --name=sapphire-wellness-partner-service ...
podman create --name=sapphire-event-ingestion-api ...
podman create --name=sapphire-charting-api ...
podman start sapphire-fitconnect
podman start sapphire-bff-api
podman start sapphire-wellness-partner-service
podman start sapphire-event-ingestion-api
podman start sapphire-charting-api
```

### Verify Deployment
---

Check that all services are running:

```bash
podman ps --filter "network=sapphire-fitconnect-network" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
```

**Expected output:**
```
NAMES                                STATUS              PORTS
sapphire-fitconnect                  Up 2 minutes        0.0.0.0:5173->5173/tcp
sapphire-bff-api                     Up 2 minutes        0.0.0.0:4000->4000/tcp
sapphire-wellness-partner-service    Up 2 minutes        0.0.0.0:8085->8085/tcp
sapphire-event-ingestion-api         Up 2 minutes        0.0.0.0:8000->8000/tcp
sapphire-charting-api                Up 2 minutes        0.0.0.0:8089->8089/tcp
```

---

## Service Details

### Sapphire FitConnect UI
---

**Container:** `sapphire-fitconnect`  
**Image:** `localhost:5001/sapphire-fitconnect:1.0.0`  
**Port:** `5173`  
**Technology:** React with Vite

**Description:**  
Frontend application providing the user interface for Sapphire FitConnect. Features include user authentication, health metrics visualization, partner discovery, wellness recommendations, and profile management.

**Configuration:**
- Environment variables loaded from `config/sapphire.env`
- Custom initialization script via `config/sapphire-ui-init/inject-env.sh`
- Runtime environment injection for dynamic configuration

**Access:**  
http://localhost:5173

### Sapphire BFF API
---

**Container:** `sapphire-bff-api`  
**Image:** `localhost:5001/sapphire-bff-api:1.0.0`  
**Port:** `4000`  
**Technology:** Node.js/Express

**Description:**  
Backend-for-Frontend API that aggregates data from multiple backend services and provides optimized endpoints tailored for the UI. Handles authentication, data transformation, and API orchestration.

**Configuration:**
- Environment variables loaded from `config/bff-api.env`
- Health check endpoint: `/health`
- Automatic health monitoring every 30 seconds

**Access:**  
http://localhost:4000

**Health Check:**
```bash
curl http://localhost:4000/health
```

### Sapphire Wellness Partner Service
---

**Container:** `sapphire-wellness-partner-service`  
**Image:** `localhost:5001/sapphire-wellness-partner-service:1.0.0`  
**Port:** `8085`  
**Technology:** Java/Spring Boot

**Description:**  
Manages wellness partner data including gyms, nutritionists, therapists, and wellness centers. Provides search, filtering, recommendations, and partner profile management capabilities.

**Configuration:**
- Environment variables loaded from `config/partner-api.env`
- Spring Boot Actuator health endpoint: `/actuator/health`
- Automatic health monitoring every 30 seconds

**Access:**  
http://localhost:8085

**Health Check:**
```bash
curl http://localhost:8085/actuator/health
```

### Sapphire Event Ingestion API
---

**Container:** `sapphire-event-ingestion-api`  
**Image:** `localhost:5001/sapphire-event-ingestion-api:1.0.0`  
**Port:** `8000`  
**Technology:** Python/FastAPI

**Description:**  
Ingests health metrics events from wearable devices and mobile applications. Validates, transforms, and publishes events to Kafka topics for downstream processing by analytics and recommendation services.

**Configuration:**
- Environment variables loaded from `config/ingestion-api.env`
- Health check endpoint: `/v1/health`
- Automatic health monitoring every 30 seconds

**Access:**  
http://localhost:8000

**Health Check:**
```bash
curl http://localhost:8000/v1/health
```

**API Documentation:**  
http://localhost:8000/docs (FastAPI Swagger UI)

### Sapphire Charting API
---

**Container:** `sapphire-charting-api`  
**Image:** `localhost:5001/sapphire-charting-api:1.0.0`  
**Port:** `8089`  
**Technology:** Java/Spring Boot

**Description:**  
Provides data visualization and charting capabilities for health metrics. Generates time-series charts, trend analysis, and comparative visualizations for activity, sleep, heart rate, and other wellness data.

**Configuration:**
- Environment variables loaded from `config/charting-api.env`
- Spring Boot Actuator health endpoint: `/actuator/health`
- Automatic health monitoring every 30 seconds

**Access:**  
http://localhost:8089

**Health Check:**
```bash
curl http://localhost:8089/actuator/health
```

---

## Configuration Management

Each service uses environment-specific configuration files located in the `config/` directory:

### Configuration Files

| File | Service | Purpose |
| ---- | ------- | ------- |
| `config/sapphire.env` | sapphire-fitconnect | UI environment variables (API endpoints, feature flags) |
| `config/bff-api.env` | sapphire-bff-api | BFF API configuration (service URLs, auth settings) |
| `config/partner-api.env` | sapphire-wellness-partner-service | Partner service configuration (database, Kafka) |
| `config/ingestion-api.env` | sapphire-event-ingestion-api | Ingestion API configuration (Kafka, Schema Registry) |
| `config/charting-api.env` | sapphire-charting-api | Charting service configuration (database, cache) |

### Common Configuration Patterns

**Database Connection:**
```env
DB_HOST=postgres
DB_PORT=5432
DB_NAME=sapphire_db
DB_USER=sapphire_user
DB_PASSWORD=sapphire_password
```

**Kafka Configuration:**
```env
KAFKA_BOOTSTRAP_SERVERS=kafka:9092
SCHEMA_REGISTRY_URL=http://schema-registry:8081
```

**Service Discovery:**
```env
KEYCLOAK_URL=http://keycloak:8080
REDIS_URL=redis://redis:6379
TEMPORAL_HOST=temporal:7233
```

### Modifying Configuration

To update service configuration:

1. Edit the appropriate `.env` file in the `config/` directory
2. Restart the affected service:
   ```bash
   podman-compose -f local-sapphire-product-setup.yml restart <service-name>
   ```

---

## Health Checks and Monitoring

All services include health check configurations that automatically monitor service availability:

### Health Check Configuration

- **Interval:** 30 seconds (how often to check)
- **Timeout:** 10 seconds (max time to wait for response)
- **Retries:** 3 attempts before marking unhealthy
- **Start Period:** 40-60 seconds (grace period during startup)

### Check Service Health Status

```bash
podman ps --format "table {{.Names}}\t{{.Status}}"
```

**Healthy output:**
```
NAMES                                STATUS
sapphire-fitconnect                  Up 10 minutes (healthy)
sapphire-bff-api                     Up 10 minutes (healthy)
sapphire-wellness-partner-service    Up 10 minutes (healthy)
sapphire-event-ingestion-api         Up 10 minutes (healthy)
sapphire-charting-api                Up 10 minutes (healthy)
```

### Manual Health Checks

Test each service endpoint directly:

```bash
# BFF API
curl http://localhost:4000/health

# Partner Service
curl http://localhost:8085/actuator/health

# Event Ingestion API
curl http://localhost:8000/v1/health

# Charting API
curl http://localhost:8089/actuator/health
```

---

## Troubleshooting

### Service Fails to Start
---

**Check container logs:**
```bash
podman logs <container-name>
```

**Common issues:**
- Missing environment variables in `.env` files
- Database connection failures (ensure PostgreSQL is running)
- Port conflicts (another service using the same port)
- Image not found in registry (verify image exists: `podman images | grep localhost:5001`)

**Solution:**
```bash
# Check if image exists
podman images | grep <service-name>

# Verify network
podman network inspect sapphire-fitconnect-network

# Check port availability
netstat -an | grep <port-number>
```

### Health Check Failures
---

**Symptoms:**
- Container shows as "unhealthy" in `podman ps`
- Service restarts repeatedly

**Check health check logs:**
```bash
podman inspect <container-name> | grep -A 10 "Health"
```

**Common causes:**
- Service taking longer than start_period to initialize
- Dependency services not available (database, Kafka, etc.)
- Health check endpoint returning non-200 status

**Solution:**
```bash
# Increase start_period in compose file if needed
# Verify dependencies are running
podman ps | grep -E "postgres|kafka|keycloak"

# Test health endpoint manually
podman exec <container-name> curl http://localhost:<port>/health
```

### Network Connectivity Issues
---

**Symptoms:**
- Services cannot communicate with each other
- Database connection errors
- Kafka connection failures

**Verify network:**
```bash
podman network inspect sapphire-fitconnect-network
```

**Check service connectivity:**
```bash
# Test from one container to another
podman exec sapphire-bff-api ping postgres
podman exec sapphire-bff-api curl http://keycloak:8080/health
```

**Solution:**
```bash
# Ensure all services are on the same network
podman inspect <container-name> | grep -A 5 "Networks"

# Restart networking if needed
podman-compose -f local-sapphire-product-setup.yml down
podman-compose -f local-sapphire-product-setup.yml up -d
```

### Image Pull Failures
---

**Symptoms:**
- Error: "image not found" or "manifest unknown"

**Verify registry:**
```bash
curl http://localhost:5001/v2/_catalog
```

**Check specific image:**
```bash
curl http://localhost:5001/v2/<service-name>/tags/list
```

**Solution:**
```bash
# Rebuild and push missing image
cd $SAPPHIRE_FITCONNECT_CODEBASE_HOME/<service-repo>
podman build -t localhost:5001/<service-name>:1.0.0 .
podman push localhost:5001/<service-name>:1.0.0
```

---

## Service Management

### View Running Services
---

```bash
podman-compose -f local-sapphire-product-setup.yml ps
```

### View Service Logs
---

**All services:**
```bash
podman-compose -f local-sapphire-product-setup.yml logs -f
```

**Specific service:**
```bash
podman-compose -f local-sapphire-product-setup.yml logs -f sapphire-bff-api
```

**Last 100 lines:**
```bash
podman logs --tail 100 sapphire-bff-api
```

### Restart Services
---

**All services:**
```bash
podman-compose -f local-sapphire-product-setup.yml restart
```

**Specific service:**
```bash
podman-compose -f local-sapphire-product-setup.yml restart sapphire-bff-api
```

### Stop Services
---

**All services:**
```bash
podman-compose -f local-sapphire-product-setup.yml down
```

**Specific service:**
```bash
podman-compose -f local-sapphire-product-setup.yml stop sapphire-bff-api
```

---

## Next Steps

After successfully deploying application services:

1. **Access the UI:**  
   Navigate to http://localhost:5173 to access the Sapphire FitConnect application

2. **Bootstrap Product Data:**  
   Initialize the system with seed data for testing:
   - User accounts
   - Partner profiles
   - Sample health metrics
   - AI model configurations

3. **Verify End-to-End Functionality:**
   - User authentication via Keycloak
   - Health metrics ingestion
   - Partner search and recommendations
   - Data visualization and charting

4. **Monitor System Health:**
   - Check service logs for errors
   - Verify Kafka message flow
   - Monitor database connections
   - Review application metrics

5. **Begin Development:**
   - Make code changes in service repositories
   - Rebuild and redeploy updated services
   - Test changes in the local environment

---

**Congratulations!** Your complete Sapphire FitConnect development environment is now operational. All platform infrastructure and application services are running and ready for development, testing, and iteration.
