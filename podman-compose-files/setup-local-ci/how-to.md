# Local CI Setup for Sapphire FitConnect Repositories
---
## Table of Contents

- [Introduction](#introduction)
- [Prerequisites](#prerequisites)
- [Create a Digital Product Home Directory](#create-a-digital-product-home-directory)
- [Launch IBM Bob in that Directory](#launch-ibm-bob-in-that-directory)
- [Manual Image Creation and Push (Example)](#manual-image-creation-and-push-example)
  - [Clone the Repository you want](#clone-the-repository-you-want)
  - [Build and Tag the Image](#build-and-tag-the-image)
  - [Push the Image to the Local Registry](#push-the-image-to-the-local-registry)
  - [Verify the Image in the Registry](#verify-the-image-in-the-registry)
- [Automatic Image Creation and Push](#automatic-image-creation-and-push)
  - [Overview](#overview)
  - [Step 1: Clone All Repositories](#step-1-clone-all-repositories)
    - [For macOS/Linux](#for-macoslinux)
    - [For Windows](#for-windows)
  - [Step 2: Build and Push All Images](#step-2-build-and-push-all-images)
    - [For macOS/Linux](#for-macoslinux-1)
    - [For Windows](#for-windows-1)
  - [Repository Configuration](#repository-configuration)
  - [Verification](#verification)

---


## Introduction
---

This guide walks through building a container image from a Sapphire FitConnect repository and pushing it to the local private registry.

## Prerequisites
---

Ensure the local registry is running before proceeding. Follow the setup guide at:

`podman-compose-files\setup-local-registry\how-to.md`


## Create a Digital Product Home Directory
---

- Create a folder in your laptop named SAPPHIRE_FITCONNECT_CODEBASE_HOME

```
➜  SAPPHIRE_FITCONNECT_CODEBASE_HOME pwd
/Users/swararoy/2026/DPDE/SAPPHIRE_FITCONNECT_CODEBASE_HOME
➜  SAPPHIRE_FITCONNECT_CODEBASE_HOME
```

## Launch IBM Bob in that Directory
---

<img width="1471" alt="image" src="https://github.ibm.com/user-attachments/assets/d7c938b5-dac4-465a-8151-fb2aa6877099" />


## Manual Image Creation and Push (Example)
---

### Clone the Repository you want
---

Clone the repository you want to build. The example below uses the Sapphire (UI) repository.

```
git clone https://github.ibm.com/IBMC-HCD-DPDE-SAPPHIRE-FITCONNECT/Sapphire.git
cd Sapphire
```

### Build and Tag the Image
---

Build the image and tag it with the local registry address.

```
podman build -t localhost:5001/sapphire-fitconnect:1.0.0 .
```

![Build Image](../images/image.png)

### Push the Image to the Local Registry

```
podman push localhost:5001/sapphire-fitconnect:1.0.0
```

![Push Image](../images/podman-push.png)

### Verify the Image in the Registry

Once pushed, the image is visible in the Registry UI at **http://localhost:80**.

![Local Registry](../images/local-registry.png)







## Automatic Image Creation and Push
---

### Overview
---

For production-scale development environments with multiple repositories, manually cloning and building each service becomes time-consuming and error-prone. The automated CI pipeline provides scripts that streamline the entire process by:

1. **Cloning all repositories** defined in the `repos.conf` configuration file into the `SAPPHIRE_FITCONNECT_CODEBASE_HOME` directory
2. **Building container images** for each repository using their respective Dockerfiles
3. **Tagging images** with the local registry address (`localhost:5001`)
4. **Pushing images** to the local private registry for use in local deployments

This automation ensures consistency across all service images, reduces manual effort, and enables rapid iteration during development. The scripts are platform-specific, with separate implementations for macOS/Linux (bash) and Windows (PowerShell).

---

### Step 1: Clone All Repositories
---

The repository cloning script reads the `repos.conf` configuration file and clones all Sapphire FitConnect repositories into your `SAPPHIRE_FITCONNECT_CODEBASE_HOME` directory. This ensures you have the complete codebase required for building all service images.

#### For macOS/Linux
---

Execute the bash script to clone all repositories:

```bash
cd sapphire-setup-podman/podman-compose-files/setup-local-ci
./scripts/product_git_clone_mac.sh
```

**What it does:**
- Reads repository URLs and names from `scripts/repos.conf`
- Clones each repository into `SAPPHIRE_FITCONNECT_CODEBASE_HOME`
- Skips repositories that already exist locally
- Provides progress feedback for each clone operation

#### For Windows
---

Execute the PowerShell script to clone all repositories:

```powershell
cd sapphire-setup-podman\podman-compose-files\setup-local-ci
.\scripts\product_git_clone_windows.ps1
```

**What it does:**
- Reads repository URLs and names from `scripts\repos.conf`
- Clones each repository into `SAPPHIRE_FITCONNECT_CODEBASE_HOME`
- Skips repositories that already exist locally
- Provides progress feedback for each clone operation

---

### Step 2: Build and Push All Images
---

After cloning all repositories, the build and push script automates the container image creation process for all services. It iterates through each repository, builds the Docker image, tags it appropriately, and pushes it to the local registry.

#### For macOS/Linux
---

Execute the bash script to build and push all images:

```bash
cd sapphire-setup-podman/podman-compose-files/setup-local-ci
./scripts/build_and_push.sh
```

**What it does:**
- Reads repository configuration from `scripts/repos.conf`
- For each repository:
  - Navigates to the repository directory
  - Builds the container image using `podman build`
  - Tags the image with `localhost:5001/<service-name>:<version>`
  - Pushes the image to the local registry using `podman push`
- Provides detailed progress output for each build and push operation
- Reports success or failure for each service

**Example output:**
```
Building image for sapphire-fitconnect...
[1/5] STEP 1/10: FROM node:18-alpine
[2/5] STEP 2/10: WORKDIR /app
...
Successfully tagged localhost:5001/sapphire-fitconnect:1.0.0
Pushing localhost:5001/sapphire-fitconnect:1.0.0...
✓ Image pushed successfully
```

#### For Windows
---

Execute the PowerShell script to build and push all images:

```powershell
cd sapphire-setup-podman\podman-compose-files\setup-local-ci
.\scripts\build_and_push_windows.ps1
```

**What it does:**
- Reads repository configuration from `scripts\repos.conf`
- For each repository:
  - Navigates to the repository directory
  - Builds the container image using `podman build`
  - Tags the image with `localhost:5001/<service-name>:<version>`
  - Pushes the image to the local registry using `podman push`
- Provides detailed progress output for each build and push operation
- Reports success or failure for each service

**Example output:**
```
Building image for sapphire-fitconnect...
[1/5] STEP 1/10: FROM node:18-alpine
[2/5] STEP 2/10: WORKDIR /app
...
Successfully tagged localhost:5001/sapphire-fitconnect:1.0.0
Pushing localhost:5001/sapphire-fitconnect:1.0.0...
✓ Image pushed successfully
```

---

### Repository Configuration
---

The `scripts/repos.conf` file defines all repositories to be cloned and built. Each line contains:

```
<repository-url>|<service-name>|<image-version>
```

**Example configuration:**
```
https://github.ibm.com/IBMC-HCD-DPDE-SAPPHIRE-FITCONNECT/Sapphire.git|sapphire-fitconnect|1.0.0
https://github.ibm.com/IBMC-HCD-DPDE-SAPPHIRE-FITCONNECT/sapphire-bff-api.git|sapphire-bff-api|1.0.0
https://github.ibm.com/IBMC-HCD-DPDE-SAPPHIRE-FITCONNECT/sapphire-user-service.git|sapphire-user-service|1.0.0
```

**Configuration fields:**
- **repository-url**: Full Git URL for cloning the repository
- **service-name**: Name used for the container image (e.g., `sapphire-bff-api`)
- **image-version**: Version tag for the container image (e.g., `1.0.0`)

To add or remove services from the automated build process, simply edit this configuration file.

---

### Verification
---

After running the automated scripts, verify that all images are successfully built and pushed:

#### Check Local Images
```bash
podman images | grep localhost:5001
```

**Expected output:**
```
localhost:5001/sapphire-fitconnect              1.0.0       abc123def456   2 minutes ago   500 MB
localhost:5001/sapphire-bff-api                 1.0.0       def456ghi789   3 minutes ago   350 MB
localhost:5001/sapphire-user-service            1.0.0       ghi789jkl012   4 minutes ago   400 MB
...
```

#### Verify Registry Contents
Access the Registry UI at **http://localhost:80** to view all pushed images.

Alternatively, query the registry API:
```bash
curl http://localhost:5001/v2/_catalog
```

**Expected output:**
```json
{
  "repositories": [
    "sapphire-fitconnect",
    "sapphire-bff-api",
    "sapphire-user-service",
    ...
  ]
}
```

#### Check Specific Image Tags
```bash
curl http://localhost:5001/v2/sapphire-fitconnect/tags/list
```

**Expected output:**
```json
{
  "name": "sapphire-fitconnect",
  "tags": ["1.0.0"]
}
```

---

### Troubleshooting
---

#### Script Permission Denied (macOS/Linux)
If you encounter permission errors, make the scripts executable:
```bash
chmod +x scripts/product_git_clone_mac.sh
chmod +x scripts/build_and_push.sh
```

#### Build Fails for Specific Service
- Check the service's Dockerfile for syntax errors
- Verify all required build dependencies are available
- Review build logs: `podman build --no-cache -t <image-name> .`

#### Push Fails - Registry Not Running
Ensure the local registry is running:
```bash
podman ps | grep registry
```

If not running, start it:
```bash
cd sapphire-setup-podman/podman-compose-files/setup-local-registry/podman-compose-files
podman-compose -f local-docker-registry.yml up -d
```

#### Repository Clone Fails
- Verify network connectivity to GitHub Enterprise
- Ensure you have proper authentication credentials configured
- Check if the repository URL in `repos.conf` is correct

---

### Next Steps
---

After successfully building and pushing all images:
1. Deploy platform infrastructure services (PostgreSQL, Kafka, Keycloak, etc.)
2. Deploy Sapphire FitConnect application services using the images from the local registry
3. Bootstrap product data for testing and development
4. Verify end-to-end functionality of the complete system
