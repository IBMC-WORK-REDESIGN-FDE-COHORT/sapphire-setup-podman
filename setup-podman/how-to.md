

# Podman Setup Guide
---

## Introduction

This guide provides a step-by-step approach to setting up the complete Podman-based development environment for Sapphire Fitconnect. The process begins with installing the core Podman ecosystem components, followed by configuring the foundational infrastructure (network and machine), establishing a local container registry, and progressively deploying the platform services and application components.

Each step builds upon the previous one, creating a production-aligned local environment capable of running the entire Sapphire Fitconnect distributed architecture—comprising approximately twenty microservices and supporting infrastructure including Kafka, PostgreSQL, Redis, Keycloak, Temporal, and feature flag management.

---

## Setup Steps

| Step | Step Name | Description | Documentation |
| ---- | --------- | ----------- | ------------- |
| 01 | Install Podman | Install Podman Desktop for graphical management, Podman Engine for container runtime execution, and podman-compose for multi-container orchestration. This establishes the foundational tooling required for all subsequent steps. | [install-podman.md](./install-podman.md) |
| 02 | Create Podman Network & Machine | Create a dedicated bridge network (`sapphire-fitconnect-network`) for DNS-enabled service communication and provision a Podman machine with sufficient resources (7 CPUs, 21GB memory, 139GB disk) to run the complete service topology. | [setup-podman.md](./setup-podman.md) |

