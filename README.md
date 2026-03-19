# 🚀 Envoy Sidecar Demo on OpenShift (s390x / LinuxONE)

## 📌 Overview

This repository demonstrates a **fully working Envoy sidecar pattern** deployed on **OpenShift** running on **IBM LinuxONE (s390x)**.

The goal of this project is to validate:

* ✅ Envoy proxy functionality on s390x
* ✅ Sidecar architecture (application + proxy)
* ✅ Kubernetes service discovery
* ✅ OpenShift deployment compatibility
* ✅ End-to-end routing through Envoy

This setup is **fully automated, reproducible, and production-aligned**, making it suitable for:

* Solution Assurance validation
* ISV onboarding (e.g., Confluent, Kafka ecosystem)
* LinuxONE demo environments
* Multi-architecture enablement

---

## 🏗️ Architecture

```
+-----------------------+
|   app container       |
|  (client requests)    |
+----------+------------+
           |
           | localhost:8080
           v
+-----------------------+
|   Envoy sidecar       |
|   (proxy / routing)   |
+----------+------------+
           |
           | backend:80 (K8s Service)
           v
+-----------------------+
|   backend pod         |
|   (nginx server)      |
+-----------------------+
```

---

## 📂 Project Structure

```
envoy-sidecar-demo-s390x/
├── deploy.sh
├── cleanup.sh
├── manifests/
│   ├── namespace.yaml
│   ├── backend.yaml
│   ├── app-envoy.yaml
│   ├── envoy-config.yaml
└── README.md
```

---

## ⚙️ Prerequisites

Before deploying, ensure:

* OpenShift CLI (`oc`) installed and configured
* Access to an OpenShift cluster (s390x preferred)
* Logged in:

  ```bash
  oc login <your-cluster>
  ```
* Permissions to create namespaces and deploy workloads

---

## 🚀 Deployment (Step-by-Step)

### 1️⃣ Clone the repository

```bash
git clone https://github.com/<your-org>/envoy-sidecar-demo-s390x.git
cd envoy-sidecar-demo-s390x
```

---

### 2️⃣ Deploy the environment

```bash
./deploy.sh
```

This script will:

* Create namespace (`envoy-demo`)
* Deploy backend (nginx)
* Create Envoy configuration (ConfigMap)
* Deploy application with Envoy sidecar
* Wait for all components to be ready
* Run automated validation

---

### 3️⃣ Expected Output

You should see:

```
🎉 ✅ VALIDATION PASSED
✔ Envoy routing is working
✔ Backend is reachable
✔ Sidecar pattern validated
```

---

## 🧪 Manual Validation (Optional)

### Test routing through Envoy

```bash
oc exec -it deployment/app-envoy -c app -n envoy-demo -- curl localhost:8080
```

Expected response:

```
Welcome to nginx!
```

---

### Check Envoy readiness

```bash
oc exec -it deployment/app-envoy -c app -n envoy-demo -- curl localhost:9901/ready
```

Expected:

```
LIVE
```

---

## 🧹 Cleanup

To remove all resources:

```bash
./cleanup.sh
```

This will:

* Delete the entire namespace (`envoy-demo`)
* Wait until all resources are fully removed
* Ensure a clean environment for redeployment

---

## 🔁 Re-deploy (Clean Test)

To validate reproducibility:

```bash
./cleanup.sh
./deploy.sh
```

This confirms:

* No hidden dependencies
* Fully automated deployment
* Consistent results across environments

---

## 🧠 Key Concepts Demonstrated

### 🔹 Envoy Sidecar Pattern

* Envoy runs alongside the application container
* Handles all outbound traffic
* Provides routing, observability, and resilience

---

### 🔹 Service Discovery (Kubernetes)

Envoy routes traffic using:

```
backend:80
```

Where:

* `backend` = Kubernetes Service
* `80` = service port

---

### 🔹 Envoy Admin Interface

Envoy exposes admin endpoints:

* `/ready` → readiness check
* `/stats` → metrics

Port:

```
9901
```

---

### 🔹 s390x / LinuxONE Compatibility

This demo validates:

* Custom Envoy image (`quay.io/tonyfieit75/envoy:v1.29`)
* OpenShift deployment on s390x
* Multi-architecture support readiness

---

## ⚠️ Notes & Troubleshooting

### Missing tools inside Envoy container

Envoy image is minimal:

* ❌ No `curl`
* ❌ No `wget`

👉 Use app container or port-forward for testing

---

### Timing issues during deployment

Handled by:

* readiness checks
* retry logic in `deploy.sh`

---

### Envoy warnings

Example:

```
no configured limit to downstream connections
```

👉 Informational only — safe to ignore for demo

---

## 🚀 Next Enhancements (Optional)

This demo can be extended with:

* 🔁 Retry policies
* ⏱️ Timeouts
* 🔥 Circuit breakers
* 📊 Prometheus metrics
* 🔐 mTLS (service mesh style)
* 🔍 Distributed tracing

---

## 🎯 Use Cases

* LinuxONE technical demos
* ISV validation pipelines
* Microservices architecture education
* OpenShift networking demonstrations
* Confluent / Kafka ecosystem integration

---

## 👤 Author

**Antoine Fievre**
Solution Architect — IBM LinuxONE / s390x

---

## 📄 License

This project is provided for demonstration and educational purposes.

