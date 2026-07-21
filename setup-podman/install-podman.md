# Install Podman Ecosystem
---
## Table of Contents

- [Introduction](#introduction)
- [The Podman Ecosystem](#the-podman-ecosystem)
- [Installation](#intallation)
  - [Install Podman Desktop](#install-podman-desktop)
  - [Ensure Podman is installed as well](#ensure-podman-is-installed-as-well)
  - [Ensure podman-compose is installed as well](#ensure-podman-compose-is-installed-as-well)
- [Verification](#verification)
  - [Launch Podman Desktop](#launch-podman-desktop)
  - [Verify Podman Engine](#verify-podman-engine)
  - [Verify podman-compose](#verify-podman-compose)

---


## Introduction
---

- `Sapphire Fitconnect` is a distributed digital product composed of roughly twenty independently deployed services backed by a diverse infrastructure stack that includes a private container registry, Kafka and Kafka Connect, PostgreSQL, vector and cache databases, an OpenTelemetry collector with a Grafana‑based backend, Arize Phoenix for agent observability, and Temporal for workflow orchestration. 

- Running this architecture on a `developer laptop` requires a `container ecosystem capable` of reproducing a production‑grade environment with strong isolation, reliable orchestration of multiple interconnected services, and consistent runtime behavior across platforms.

- The Podman ecosystem—combining `Podman Engine, Podman Desktop, and podman‑compose—provides` a secure, daemonless, and standards‑compliant foundation for managing these components locally. It allows developers to start and iterate on the `entire Sapphire Fitconnect service topology` in a `controlled, reproducible environment`, ensuring that complex dependencies and interactions can be validated early in the development lifecycle without relying on shared or remote infrastructure.


## The Podman Ecosystem
---

- `Podman Desktop`, `Podman Engine`, and `podman‑compose` together form a containerized development ecosystem that enables multi‑service, multi‑repository applications to run reliably on a local workstation.

- `Podman Engine` provides the core container runtime, offering a daemonless, OCI‑compliant execution environment that mirrors production‑grade container behavior. It supports rootless operation, improving security while maintaining compatibility with standard container workflows.
  
- `Podman Desktop` adds a graphical management layer on top of the engine, simplifying tasks such as building images, controlling containers, managing pods, and integrating with local development tools. It acts as a central interface for working with containerized services, helping developers monitor resource usage, troubleshoot issues, and streamline container lifecycle operations without relying solely on command‑line tooling.
  
- `podman‑compose` extends this environment by enabling orchestration of multi‑container applications defined in a Compose file. It interprets service definitions, networks, and volumes to coordinate the startup and interaction of multiple components—useful for digital products composed of several independent services and repositories.

Together, these tools provide a unified, production‑aligned development setup that allows complex distributed applications to be executed consistently and efficiently on a laptop, supporting iterative development and rapid local testing.


## Intallation
---


### Install Podman Desktop
---

- For Windows users - please use https://podman-desktop.io/docs/installation/windows-install, you can take additional help from https://developers.redhat.com/articles/2023/09/27/how-install-and-use-podman-desktop-windows#getting_started_with_podman_desktop

- For Mac users  - please use https://podman-desktop.io/docs/installation/macos-install


### Ensure Podman is installed as well
---

Podman Desktop can install Podman for you. Upon initial installation, if Podman is not detected, it will prompt you to install it. It guides you through setting up the necessary container engine—including WSL 2 on Windows—directly from its interface. 

### Ensure podman-compose is installed as well
---

Please use https://www.datacamp.com/tutorial/podman-compose

## Verification
---

### Launch Podman Desktop
---

Verify you are able to Launch Podman Desktop
<img width="1496" alt="image" src="https://github.ibm.com/user-attachments/assets/3b047d5b-f04b-4262-9188-f09af98af25e" />

### Verify Podman Engine
---


```
➜  ~ podman version
Client:        Podman Engine
Version:       5.8.1
API Version:   5.8.1
Go Version:    go1.26.1
Git Commit:    c6077f645788743258a1a749f8005b4fb3cbe533
Built:         Thu Mar 12 01:25:05 2026
Build Origin:  pkginstaller
OS/Arch:       darwin/arm64

Server:       Podman Engine
Version:      5.8.1
API Version:  5.8.1
Go Version:   go1.25.7 X:nodwarf5
Git Commit:   c6077f645788743258a1a749f8005b4fb3cbe533
Built:        Wed Mar 11 05:30:00 2026
OS/Arch:      linux/arm64

```

### Verify podman-compose
---

```
➜  SAPPHIRE_FITCONNECT_CODEBASE_HOME podman-compose version
podman-compose version 1.5.0
podman version 5.8.1

```



