# Setup Podman Network and Podman Machine
---
## Table of Contents

- [Introduction](#introduction)
  - [Podman Network Configuration](#podman-network-configuration)
  - [Podman Machine Provisioning](#podman-machine-provisioning)
- [Create Podman Network](#create-podman-network)
- [Create Podman Machine](#create-podman-machine)

---


## Introduction
---

After installing the Podman ecosystem, the next critical step is to establish the foundational infrastructure required for running the Sapphire Fitconnect distributed architecture locally. This involves two key components:

### Podman Network Configuration

A dedicated container network provides isolated, DNS-enabled communication between services. The `sapphire-fitconnect-network` is a bridge-mode network that:

- Enables service discovery through DNS resolution, allowing containers to communicate using service names rather than IP addresses
- Provides network isolation from other container workloads on the host
- Allocates a dedicated subnet (e.g., `10.89.2.0/24`) with automatic IP address management via the host-local IPAM driver
- Supports both IPv4 communication and container-to-container connectivity without exposing services to the host network unnecessarily

This network acts as the communication backbone for all Sapphire Fitconnect services, ensuring that components like Kafka, PostgreSQL, Redis, and application services can interact reliably within a controlled network boundary.

### Podman Machine Provisioning

On macOS and Windows, Podman requires a lightweight Linux virtual machine to execute containers, as the container runtime depends on Linux kernel features. The Podman machine:

- Provides a dedicated, isolated Linux environment (using libkrun or QEMU virtualization) optimized for container execution
- Allocates configurable compute resources (CPUs, memory, disk) tailored to the resource demands of the Sapphire Fitconnect service topology
- Runs in rootful mode to support privileged operations required by certain infrastructure components (e.g., Kafka Connect, PostgreSQL initialization scripts)
- Maintains persistent storage for container images, volumes, and configuration, ensuring that the development environment survives machine restarts
- Exposes a Podman API socket for seamless integration with Podman Desktop and CLI tools

For the Sapphire Fitconnect architecture—comprising approximately twenty services and supporting infrastructure—a machine configuration with at least 7 CPUs, 21GB of memory, and 139GB of disk space ensures sufficient capacity for concurrent service execution, image storage, and volume data.

Together, the Podman network and machine form the runtime foundation that enables the entire Sapphire Fitconnect ecosystem to operate locally with production-like behavior, supporting iterative development, integration testing, and troubleshooting without dependency on remote infrastructure.


## Create Podman Network
---

The `sapphire-fitconnect-network` must be created before launching any services to ensure all containers can communicate through DNS-based service discovery. This bridge network automatically assigns IP addresses from a dedicated subnet and enables containers to resolve each other by service name, eliminating the need for hardcoded IP addresses in configuration files. The network persists across container restarts and provides the isolated communication layer required for the multi-service Sapphire Fitconnect architecture.

```

➜  ~ podman network create sapphire-fitconnect-network
sapphire-fitconnect-network

➜  ~ podman network inspect sapphire-fitconnect-network
[
     {
          "name": "sapphire-fitconnect-network",
          "id": "3c547cfb887e952daae1ca4a919988cb32f16a469b452a42c976612669e26b03",
          "driver": "bridge",
          "network_interface": "podman3",
          "created": "2026-04-19T18:24:56.650516585+05:30",
          "subnets": [
               {
                    "subnet": "10.89.2.0/24",
                    "gateway": "10.89.2.1"
               }
          ],
          "ipv6_enabled": false,
          "internal": false,
          "dns_enabled": true,
          "ipam_options": {
               "driver": "host-local"
          },
          "containers": {}
     }
]

```

## Create Podman Machine
---

The Podman machine provides the Linux execution environment required for running containers on macOS and Windows. For Sapphire Fitconnect, the machine should be configured with sufficient resources to handle concurrent execution of approximately twenty services plus supporting infrastructure components like Kafka, PostgreSQL, and Redis. The recommended configuration allocates 7 CPUs, 21GB of memory, and 139GB of disk space, with rootful mode enabled to support privileged operations required by certain infrastructure services.

<img width="945" alt="image" src="https://github.ibm.com/user-attachments/assets/a1da4edf-d078-47c2-b0e4-2b038829d202" />

<img width="1265" alt="image" src="https://github.ibm.com/user-attachments/assets/d9a606c2-ac12-4cd8-99fd-ea4bfef77fd6" />

<img width="1213" alt="image" src="https://github.ibm.com/user-attachments/assets/ade93877-ada9-49ac-8e66-ee9cda513044" />

<img width="1231" alt="image" src="https://github.ibm.com/user-attachments/assets/4b8b5db7-13da-4fcc-b1b3-07e63c63230b" />

<img width="643" alt="image" src="https://github.ibm.com/user-attachments/assets/eb320909-7371-4f9a-810d-f24eb5c4fc49" />


```
➜  ~ podman machine list
NAME                VM TYPE     CREATED        LAST UP            CPUS        MEMORY      DISK SIZE
podman-machine-sfc  libkrun     3 minutes ago  Currently running  7           21.42GiB    139GiB

➜  ~ podman machine inspect podman-machine-sfc
[
     {
          "ConfigDir": {
               "Path": "/Users/swararoy/.config/containers/podman/machine/libkrun"
          },
          "ConnectionInfo": {
               "PodmanSocket": {
                    "Path": "/var/folders/n4/117r05f16vb7mv23gr_8c92r0000gn/T/podman/podman-machine-sfc-api.sock"
               },
               "PodmanPipe": null
          },
          "Created": "2026-04-19T20:27:59.157444+05:30",
          "LastUp": "0001-01-01T00:00:00Z",
          "Name": "podman-machine-sfc",
          "Resources": {
               "CPUs": 7,
               "DiskSize": 139,
               "Memory": 21934,
               "USBs": []
          },
          "SSHConfig": {
               "IdentityPath": "/Users/swararoy/.local/share/containers/podman/machine/machine",
               "Port": 51000,
               "RemoteUsername": "core"
          },
          "State": "running",
          "UserModeNetworking": true,
          "Rootful": true,
          "Rosetta": false
     }
]

```


