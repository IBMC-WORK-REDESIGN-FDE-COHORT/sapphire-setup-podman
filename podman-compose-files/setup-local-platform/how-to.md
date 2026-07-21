# Setup Local Platform Infrastructure
---
## Table of Contents

- [Introduction](#introduction)
- [Platform Deployment Sequence](#platform-deployment-sequence)
- [Prerequisites](#prerequisites)
- [Verification Commands](#verification-commands)
  - [Feature Flag Platform (Unleash)](#feature-flag-platform-unleash)
  - [PostgreSQL Platform](#postgresql-platform)
  - [Keycloak Platform](#keycloak-platform)
  - [Kafka Platform](#kafka-platform)
  - [Kafka Connect Platform](#kafka-connect-platform)
  - [Temporal Platform](#temporal-platform)
  - [Redis Platform](#redis-platform)
- [Hashicorp Vault (Optional)](#hashicorp-vault-optional)
- [Troubleshooting](#troubleshooting)
  - [Service Fails to Start](#service-fails-to-start)
  - [Database Connection Issues](#database-connection-issues)
  - [Kafka Topic Creation Fails](#kafka-topic-creation-fails)
- [Next Steps](#next-steps)

---


## Introduction

This guide outlines the sequential deployment of platform infrastructure services required to support the Sapphire Fitconnect application ecosystem. Each platform component must be deployed in the specified order to ensure proper dependency resolution and service initialization.

The platform stack includes feature flag management (Unleash), persistent data storage (PostgreSQL), authentication and authorization (Keycloak), event streaming (Kafka), data integration (Kafka Connect), workflow orchestration (Temporal), and caching (Redis). These services form the foundational infrastructure layer upon which the Sapphire Fitconnect microservices operate.

All services are deployed using `podman-compose` with pre-configured YAML files that define service specifications, network attachments, volume mounts, and environment variables. Each deployment step should be verified for successful startup before proceeding to the next component.

---

## Platform Deployment Sequence

| Step | Platform Component | Podman Compose Command | Description |
| ---- | ------------------ | ---------------------- | ----------- |
| 1 | Feature Flag Platform | `cd local-feature-flag-plartform && podman-compose -f local-feature-flag-platform-setup.yml up -d` | Deploy Unleash feature flag management platform for controlling feature rollouts and A/B testing across services. Provides API for feature flag evaluation and admin UI for flag configuration. |
| 2 | PostgreSQL Platform | `cd local-postgresql-platform && podman-compose -f local-postgresql-platform.yml up -d` | Deploy PostgreSQL database instances for application data storage and PgAdmin for database management. Includes initialization scripts for creating databases (Keycloak, Sapphire) and bootstrapping partner data. |
| 3 | Keycloak Platform | `cd local-keycloak-platform && podman-compose -f keycloak-podman-compose.yml up -d` | Deploy Keycloak identity and access management platform for authentication, authorization, and user management. Imports pre-configured realm with clients, roles, and users for local development. |
| 4 | Kafka Platform | `cd local-kafka-platform && podman-compose -f local-kafka-platform-setup.yml up -d` | Deploy Kafka ecosystem including Kafka broker for event streaming, Schema Registry for Avro schema management, and Kafka UI for monitoring. Includes initialization scripts for creating topics and registering schemas. |
| 5 | Kafka Connect Platform | `cd local-kafka-connect-platform && podman-compose -f local-kafka-connect-platform-setup.yml up -d` | Deploy Kafka Connect for streaming data integration between Kafka and external systems (PostgreSQL). Includes connector configurations for sink operations to persist event data. |
| 6 | Temporal Platform | `cd local-temporal-platform && podman-compose -f local-temporal-platform-setup.yml up -d` | Deploy Temporal workflow orchestration platform for durable execution of long-running workflows. Provides workflow engine, web UI for monitoring, and persistence layer for workflow state. |
| 7 | Redis Platform | `cd local-redis-platform && podman-compose -f local-redis-platform-setup.yml up -d` | Deploy Redis for distributed caching, session management, and rate limiting. Provides in-memory data store for high-performance data access patterns. |

---

## Prerequisites

Before deploying platform services, ensure:
- Podman network `sapphire-fitconnect-network` is created
- Podman machine is running with sufficient resources (7 CPUs, 21GB memory, 139GB disk)
- All commands are executed from the `sapphire-setup-podman/podman-compose-files/setup-local-platform/podman-compose-files/` directory

---

## Verification Commands

After each deployment, verify service health:

### Feature Flag Platform (Unleash)
```bash
podman ps | grep unleash
curl http://localhost:4242/health
```

### PostgreSQL Platform
```bash
podman ps | grep postgres
podman exec postgres psql -U postgres -c "\l"
```

### Keycloak Platform
```bash
podman ps | grep keycloak
curl http://localhost:8080/health
```

### Kafka Platform
```bash
podman ps | grep kafka
podman exec kafka kafka-topics --bootstrap-server localhost:9092 --list
```

### Kafka Connect Platform
```bash
podman ps | grep kafka-connect
curl http://localhost:8083/connectors
```

### Temporal Platform
```bash
podman ps | grep temporal
curl http://localhost:7233/health
```

### Redis Platform
```bash
podman ps | grep redis
podman exec redis redis-cli ping
```

---



## Troubleshooting

### Service Fails to Start
- Check container logs: `podman logs <container-name>`
- Verify network connectivity: `podman network inspect sapphire-fitconnect-network`
- Ensure no port conflicts: `podman ps -a`

### Database Connection Issues
- Verify PostgreSQL is running: `podman ps | grep postgres`
- Check database initialization: `podman logs postgres`
- Test connection: `podman exec postgres psql -U postgres -c "SELECT version();"`

### Kafka Topic Creation Fails
- Check Kafka broker logs: `podman logs kafka`
- Verify Schema Registry: `curl http://localhost:8081/subjects`
- List topics: `podman exec kafka kafka-topics --bootstrap-server localhost:9092 --list`

---

## Next Steps

After successfully deploying all platform services, proceed to:
1. Setup Local Docker Image Registry
2. Run CI Pipeline to build service images
3. Deploy Sapphire Fitconnect application services
4. Bootstrap product data (AI and non-AI components)
