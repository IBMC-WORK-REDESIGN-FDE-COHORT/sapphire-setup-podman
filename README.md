# Sapphire FitConnect - Local Development Environment Setup
---

## Table of Contents

- [Introduction](#introduction)
  - [What is Sapphire FitConnect?](#what-is-sapphire-fitconnect)
  - [Why This Setup Guide?](#why-this-setup-guide)
  - [Architecture Overview](#architecture-overview)
  - [Prerequisites](#prerequisites)
- [High-Level Setup Guidance](#high-level-setup-guidance)
- [Quick Start](#quick-start)
- [Verification](#verification)
  - [Check All Services Running](#check-all-services-running)
  - [Access Key Services](#access-key-services)
  - [Verify Data](#verify-data)
- [Troubleshooting](#troubleshooting)
  - [Common Issues](#common-issues)
  - [Getting Help](#getting-help)
- [Maintenance](#maintenance)
  - [Updating Services](#updating-services)
  - [Cleanup](#cleanup)
- [Development Workflow](#development-workflow)
- [Additional Resources](#additional-resources)
- [Contributing](#contributing)
- [Support](#support)

---

## Introduction

Welcome to the Sapphire FitConnect local development environment setup guide. This repository provides a comprehensive, step-by-step approach to establishing a complete, production-aligned containerized development environment for the Sapphire FitConnect digital health platform.

### What is Sapphire FitConnect?

Sapphire FitConnect is a distributed digital health platform composed of approximately twenty independently deployed microservices, backed by a sophisticated infrastructure stack including:

- **Container Orchestration**: Podman ecosystem for secure, daemonless container management
- **Event Streaming**: Kafka and Kafka Connect for real-time health metrics processing
- **Data Storage**: PostgreSQL for relational data, Redis for caching
- **Authentication**: Keycloak for identity and access management
- **Workflow Orchestration**: Temporal for durable workflow execution
- **Feature Management**: Unleash for feature flag control
- **Observability**: OpenTelemetry with Grafana-based monitoring
- **AI/ML**: Agent observability with Arize Phoenix

### Why This Setup Guide?

Running a complex distributed architecture on a developer laptop requires careful orchestration of multiple interconnected services with proper isolation, reliable networking, and consistent runtime behavior. This guide provides:

1. **Sequential Setup Process**: Each step builds upon the previous, ensuring dependencies are satisfied in the correct order
2. **Production Alignment**: Local environment mirrors production behavior for reliable testing
3. **Comprehensive Documentation**: Detailed instructions for every component and troubleshooting guidance
4. **Cross-Platform Support**: Instructions for both macOS/Linux and Windows environments
5. **Automation Scripts**: Automated cloning, building, and deployment of all services
6. **Realistic Test Data**: Bootstrap process generates 7 days of health metrics for multiple users

### Architecture Overview

The setup process establishes three distinct layers:

**1. Foundation Layer (Podman Ecosystem)**
- Podman Desktop for graphical management
- Podman Engine for container runtime
- podman-compose for multi-container orchestration
- Dedicated network and machine configuration

**2. Platform Layer (Infrastructure Services)**
- PostgreSQL + PgAdmin (data storage and management)
- Keycloak (authentication and authorization)
- Kafka ecosystem (event streaming and schema management)
- Kafka Connect (data integration)
- Temporal (workflow orchestration)
- Redis (caching and session management)
- Unleash (feature flag management)

**3. Application Layer (Microservices)**
- Sapphire FitConnect UI (React/Vite frontend)
- BFF API (Node.js backend-for-frontend)
- Wellness Partner Service (Java/Spring Boot)
- Event Ingestion API (Python/FastAPI)
- Charting API (Java/Spring Boot)
- Additional microservices (~15 more)

### Prerequisites

Before beginning this setup, ensure you have:

- **Hardware**: Minimum 32GB RAM, 200GB available disk space
- **Operating System**: macOS, Windows, or Linux
- **Permissions**: Administrative/sudo privileges for software installation
- **Network**: Stable internet connection for downloading images and dependencies
- **Time**: Approximately 2-3 hours for complete setup (first time)

---

## High-Level Setup Guidance

Follow these steps in sequence to establish your complete Sapphire FitConnect development environment. Each step includes detailed documentation with commands, verification procedures, and troubleshooting guidance.

| Step | Task | Description | Documentation |
| ---- | ---- | ----------- | ------------- |
| **1** | **Install Podman Ecosystem** | Install Podman Desktop for graphical container management, Podman Engine for container runtime execution, and podman-compose for multi-container orchestration. This establishes the foundational tooling required for all subsequent steps. | [setup-podman/how-to.md](./setup-podman/how-to.md) |
| **2** | **Setup Podman Network & Machine** | Create a dedicated bridge network (`sapphire-fitconnect-network`) for DNS-enabled service communication and provision a Podman machine with sufficient resources (7 CPUs, 21GB memory, 139GB disk) to run the complete service topology. | [setup-podman/setup-podman.md](./setup-podman/setup-podman.md) |
| **3** | **Setup Local Container Registry** | Establish a local private container registry for storing and distributing custom-built service images. Includes registry UI for image management and verification. All subsequent service images will be pushed to `localhost:5001`. | [podman-compose-files/setup-local-registry/how-to.md](./podman-compose-files/setup-local-registry/how-to.md) |
| **4** | **Run CI Pipeline (Build Images)** | Execute automated scripts to clone all Sapphire FitConnect repositories and build container images for each service. Includes platform-specific scripts for macOS/Linux (bash) and Windows (PowerShell). Images are tagged and pushed to the local registry. | [podman-compose-files/setup-local-ci/how-to.md](./podman-compose-files/setup-local-ci/how-to.md) |
| **5** | **Deploy Platform Infrastructure** | Deploy foundational platform services in sequence: Feature Flags (Unleash), PostgreSQL + PgAdmin, Keycloak, Kafka ecosystem, Kafka Connect, Temporal, and Redis. Each service includes health checks, initialization scripts, and configuration management. | [podman-compose-files/setup-local-platform/how-to.md](./podman-compose-files/setup-local-platform/how-to.md) |
| **6** | **Deploy Application Services (CD)** | Deploy Sapphire FitConnect application microservices using podman-compose. Includes UI, BFF API, Partner Service, Event Ingestion API, Charting API, and additional services. All services connect to the platform infrastructure and local registry. | [podman-compose-files/setup-local-cd/how-to.md](./podman-compose-files/setup-local-cd/how-to.md) |
| **7** | **Bootstrap Product Data** | Generate realistic health metrics data for multiple user profiles over a 7-day period. Uses K6 load testing tool to ingest metrics through the Event Ingestion API, populating the system with test data for development and testing. | [podman-compose-files/setup-data-bootstrap/how-to.md](./podman-compose-files/setup-data-bootstrap/how-to.md) |

---

## Quick Start

For experienced users familiar with containerized environments:

```bash
# Step 1: Install Podman (follow platform-specific instructions)
# See: setup-podman/how-to.md

# Step 2: Create network and machine
podman network create sapphire-fitconnect-network
# Create machine via Podman Desktop UI

# Step 3: Setup local registry
cd podman-compose-files/setup-local-registry/podman-compose-files
podman-compose -f local-docker-registry.yml up -d

# Step 4: Clone repos and build images
cd ../../setup-local-ci
./scripts/product_git_clone_mac.sh  # or product_git_clone_windows.ps1
./scripts/build_and_push.sh         # or build_and_push_windows.ps1

# Step 5: Deploy platform services (in sequence)
cd ../setup-local-platform/podman-compose-files
cd local-feature-flag-plartform && podman-compose -f local-feature-flag-platform-setup.yml up -d
cd ../local-postgresql-platform && podman-compose -f local-postgresql-platform.yml up -d
cd ../local-keycloak-platform && podman-compose -f keycloak-podman-compose.yml up -d
cd ../local-kafka-platform && podman-compose -f local-kafka-platform-setup.yml up -d
cd ../local-kafka-connect-platform && podman-compose -f local-kafka-connect-platform-setup.yml up -d
cd ../local-temporal-platform && podman-compose -f local-temporal-platform-setup.yml up -d
cd ../local-redis-platform && podman-compose -f local-redis-platform-setup.yml up -d

# Step 6: Deploy application services
cd ../../setup-local-cd/podman-compose-files
podman-compose -f local-sapphire-product-setup.yml up -d

# Step 7: Bootstrap data
cd ../../setup-data-bootstrap
podman-compose -f bootstrap-data-setup.yml up
```

---

## Verification

After completing all steps, verify your environment:

### Check All Services Running

```bash
podman ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
```

**Expected:** ~30+ containers running (platform + application services)

### Access Key Services

| Service | URL | Purpose |
| ------- | --- | ------- |
| **Sapphire FitConnect UI** | http://localhost:5173 | Main application interface |
| **Registry UI** | http://localhost:80 | Container image registry |
| **PgAdmin** | http://localhost:5050 | Database management |
| **Keycloak Admin** | http://localhost:8080/admin | Identity management |
| **Kafka UI** | http://localhost:8080 | Kafka monitoring |
| **Temporal UI** | http://localhost:8070 | Workflow monitoring |

### Verify Data

```bash
# Check database
podman exec -it postgres psql -U postgres -d sapphire_db -c "SELECT COUNT(*) FROM health_metrics;"

# Check Kafka topics
podman exec kafka kafka-topics --bootstrap-server localhost:9092 --list
```

---

## Troubleshooting

### Common Issues

**Services fail to start:**
- Verify Podman machine has sufficient resources
- Check network connectivity: `podman network inspect sapphire-fitconnect-network`
- Review service logs: `podman logs <container-name>`

**Port conflicts:**
- Ensure no other services are using required ports
- Check with: `netstat -an | grep <port>`

**Image not found:**
- Verify local registry is running: `curl http://localhost:5001/v2/_catalog`
- Rebuild and push missing images

**Database connection failures:**
- Ensure PostgreSQL is running: `podman ps | grep postgres`
- Check initialization logs: `podman logs postgres`

### Getting Help

For detailed troubleshooting guidance, refer to the specific how-to documentation for each step. Each guide includes:
- Common error scenarios
- Diagnostic commands
- Solution procedures
- Verification steps

---

## Maintenance

### Updating Services

To update a specific service:

```bash
# Rebuild image
cd $SAPPHIRE_FITCONNECT_CODEBASE_HOME/<service-repo>
podman build -t localhost:5001/<service-name>:1.0.0 .
podman push localhost:5001/<service-name>:1.0.0

# Restart service
cd sapphire-setup-podman/podman-compose-files/setup-local-cd/podman-compose-files
podman-compose -f local-sapphire-product-setup.yml restart <service-name>
```

### Cleanup

**Stop all services:**
```bash
# Stop application services
cd podman-compose-files/setup-local-cd/podman-compose-files
podman-compose -f local-sapphire-product-setup.yml down

# Stop platform services (reverse order)
cd ../../setup-local-platform/podman-compose-files
# Stop each platform service...
```

**Remove all containers and volumes:**
```bash
podman system prune -a --volumes
```

**Reset environment:**
```bash
# Remove network
podman network rm sapphire-fitconnect-network

# Remove machine (via Podman Desktop UI)
```

---

## Development Workflow

Once your environment is running:

1. **Make code changes** in service repositories under `$SAPPHIRE_FITCONNECT_CODEBASE_HOME`
2. **Rebuild affected service** image
3. **Push to local registry**
4. **Restart service** to pick up changes
5. **Test changes** in the local environment
6. **Verify** through UI, logs, and monitoring tools

---

## Additional Resources

- **Podman Documentation**: https://docs.podman.io/
- **Podman Desktop**: https://podman-desktop.io/
- **Kafka Documentation**: https://kafka.apache.org/documentation/
- **Keycloak Documentation**: https://www.keycloak.org/documentation
- **Temporal Documentation**: https://docs.temporal.io/

---

## Contributing

When contributing to Sapphire FitConnect:

1. Ensure your local environment is up-to-date
2. Test changes thoroughly in the local environment
3. Update relevant documentation
4. Follow coding standards and best practices
5. Submit pull requests with clear descriptions

---

## Support

For issues or questions:

1. Check the troubleshooting section in relevant how-to guides
2. Review service logs for error messages
3. Verify all prerequisites are met
4. Consult team documentation and knowledge base

---

**Version**: 1.0.0  
**Last Updated**: April 2026  
**Maintained By**: Sapphire FitConnect Development Team

---

**Ready to begin?** Start with [Step 1: Install Podman Ecosystem](./setup-podman/how-to.md)
