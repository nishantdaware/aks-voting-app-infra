# README.md (Production-grade version)

# AKS Voting App Deployment using Terraform and Helm

This project demonstrates provisioning an Azure Kubernetes Service (AKS) cluster using Terraform and deploying a containerized voting application using Helm with support for multiple deployment strategies, versioning, and rollback.

---

# Architecture Overview

Application Components:

- Frontend: dockersamples/examplevotingapp_vote:latest
- Backend: redis:7.0
- Platform: Azure Kubernetes Service (AKS)
- Infrastructure provisioning: Terraform
- Application deployment: Helm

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

This project demonstrates two Kubernetes deployment strategies:

* RollingUpdate
* Recreate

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
* Used for breaking or incompatible changes

---

# Strategy Comparison

| Feature           | RollingUpdate | Recreate         |
| ----------------- | ------------- | ---------------- |
| Downtime          | No            | Yes              |
| Pod replacement   | Gradual       | Immediate        |
| Availability      | High          | Temporary outage |
| Recommended usage | Production    | Breaking changes |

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
```

---

# Rollback Capability

Rollback to previous version:

```bash
helm rollback azure-vote 1
```

Verify rollback:

```bash
kubectl describe deployment azure-vote-front
```

Output:

```
StrategyType: RollingUpdate
```

Helm creates a new revision during rollback.

---

# Scaling Application

Scale frontend replicas:

```bash
kubectl scale deployment azure-vote-front --replicas=3
```

---

# Verify LoadBalancer Service

```bash
kubectl get svc azure-vote-front
```

Access application:

```
http://<external-ip>
```

---

# Key DevOps Concepts Demonstrated

Infrastructure as Code using Terraform
Kubernetes Deployments and Services
Helm chart creation and templating
RollingUpdate and Recreate strategies
Helm versioning and rollback
Zero downtime deployment
Release lifecycle management

---

# Tools and Technologies Used

Azure Kubernetes Service (AKS)
Terraform
Helm
Docker
Kubernetes
Redis

---

# Production Best Practices Demonstrated

Helm based deployment
Version controlled releases
Rollback capability
Multiple deployment strategies
Infrastructure as Code
Declarative configuration

---

# Outcome

Successfully deployed and managed a production-style Kubernetes application with full lifecycle management including deployment, upgrade, strategy switching, and rollback.

---
