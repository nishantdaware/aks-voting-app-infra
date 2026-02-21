# README.md

# AKS Voting App Deployment using Terraform and Helm

This project demonstrates provisioning an Azure Kubernetes Service (AKS) cluster using Terraform and deploying a containerized voting application using Helm with support for multiple deployment strategies, versioning, traffic switching, and rollback.

The project showcases real production deployment strategies including RollingUpdate, Recreate, and Blue-Green deployments.

---

# Architecture Overview

Application Components:

- Frontend: dockersamples/examplevotingapp_vote:latest
- Backend: redis:7.0
- Platform: Azure Kubernetes Service (AKS)
- Infrastructure provisioning: Terraform
- Application deployment: Helm
- Traffic routing: Kubernetes Service (LoadBalancer)

---

# Infrastructure Deployment using Terraform

Initialize Terraform:

```bash
terraform init
````

Plan infrastructure:

```bash
terraform plan
```

Deploy AKS cluster:

```bash
terraform apply
```

Configure kubectl:

```bash
az aks get-credentials --resource-group <rg-name> --name <aks-name>
```

Verify cluster:

```bash
kubectl get nodes
```

---

# Application Deployment using Helm

Install application:

```bash
helm install azure-vote ./Helm/azure-vote
```

Verify deployment:

```bash
kubectl get pods
kubectl get svc
```

---

# Deployment Strategies Implemented

This project demonstrates three Kubernetes deployment strategies:

* RollingUpdate (Zero downtime)
* Recreate (Full replacement)
* Blue-Green (Traffic switching deployment)

---

# RollingUpdate Strategy (Zero Downtime)

Configured in:

```
rolling-values.yaml
```

Apply:

```bash
helm upgrade azure-vote ./Helm/azure-vote -f Helm/azure-vote/rolling-values.yaml
```

Observed Behavior:

```
azure-vote-front-oldpod1   Running
azure-vote-front-oldpod2   Running
azure-vote-front-oldpod3   Running

azure-vote-front-newpod1   Pending → Running

azure-vote-front-oldpod1   Terminating

azure-vote-front-newpod2   Running

azure-vote-front-oldpod2   Terminating

azure-vote-front-newpod3   Running

azure-vote-front-oldpod3   Terminating
```

Key Characteristics:

* New pods created before old pods terminated
* Minimum number of pods always running
* Zero downtime deployment
* Recommended production strategy

---

# Recreate Strategy (Downtime occurs)

Configured in:

```
recreate-values.yaml
```

Apply:

```bash
helm upgrade azure-vote ./Helm/azure-vote -f Helm/azure-vote/recreate-values.yaml
```

Observed Behavior:

```
azure-vote-front-oldpod1   Terminating
azure-vote-front-oldpod2   Terminating
azure-vote-front-oldpod3   Terminating

(no frontend pods running temporarily)

azure-vote-front-newpod1   Pending → Running
azure-vote-front-newpod2   Pending → Running
azure-vote-front-newpod3   Pending → Running
```

Key Characteristics:

* All old pods terminated first
* New pods created after termination
* Temporary downtime occurs
* Used when breaking or incompatible changes exist

---

# Blue-Green Deployment Strategy (Zero Downtime Traffic Switching)

Blue-Green deployment runs two identical environments:

* BLUE → Current production version
* GREEN → New version

Traffic switching is controlled using Kubernetes Service selector.

Configured using:

```
blue.yaml
green.yaml
```

Deploy GREEN environment:

```bash
helm upgrade azure-vote ./Helm/azure-vote -f Helm/azure-vote/green.yaml
```

Pods created:

```
azure-vote-front-green-xxxxx   Running
```

Service routes traffic to GREEN pods.

Switch to BLUE environment:

```bash
helm upgrade azure-vote ./Helm/azure-vote -f Helm/azure-vote/blue.yaml
```

Pods created:

```
azure-vote-front-blue-xxxxx   Running
```

Service selector updated automatically:

```yaml
selector:
  app: azure-vote-front
  version: blue
```

Traffic instantly switches to BLUE pods.

Key Characteristics:

* Zero downtime traffic switching
* Instant rollback capability
* Both environments isolated
* Safest deployment strategy for production systems

---

# Deployment Strategy Comparison

| Feature          | RollingUpdate | Recreate  | Blue-Green             |
| ---------------- | ------------- | --------- | ---------------------- |
| Downtime         | No            | Yes       | No                     |
| Pod replacement  | Gradual       | Immediate | Instant traffic switch |
| Rollback speed   | Medium        | Slow      | Instant                |
| Production usage | Very common   | Limited   | Enterprise-grade       |

---

# Helm Versioning and Release Management

View release history:

```bash
helm history azure-vote
```

Example:

```
REVISION  STATUS      DESCRIPTION
1         deployed    Install complete
2         deployed    Upgrade complete
3         deployed    Upgrade complete
4         deployed    Rollback to revision
```

---

# Rollback Capability

Rollback to previous version:

```bash
helm rollback azure-vote 2
```

Verify rollback:

```bash
kubectl get pods
```

Helm restores previous deployment configuration automatically.

---

# Verify LoadBalancer Service

```bash
kubectl get svc azure-vote-front
```

Example Output:

```
NAME               TYPE           EXTERNAL-IP
azure-vote-front   LoadBalancer   20.xx.xx.xx
```

Access application:

```
http://<external-ip>
```

---

# Key DevOps Concepts Demonstrated

* Infrastructure as Code using Terraform
* AKS cluster provisioning
* Helm chart creation and templating
* RollingUpdate deployment strategy
* Recreate deployment strategy
* Blue-Green deployment strategy
* Helm versioning and rollback
* Kubernetes Service based traffic switching
* Zero downtime deployments
* Release lifecycle management

---

# Tools and Technologies Used

* Azure Kubernetes Service (AKS)
* Terraform
* Helm
* Kubernetes
* Docker
* Redis

---

# Production Best Practices Demonstrated

* Infrastructure as Code
* Helm-based deployments
* Multiple deployment strategies
* Traffic-controlled releases
* Version-controlled deployments
* Safe rollback capability
* Zero downtime release management

---

# Outcome

Successfully deployed and managed a production-grade Kubernetes application on AKS demonstrating RollingUpdate, Recreate, and Blue-Green deployment strategies with Helm versioning, traffic switching, and rollback support.

---
