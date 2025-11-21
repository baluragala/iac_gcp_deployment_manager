## **📘 Problem Statement: Automated Provisioning of a Secure Web Application Stack**

Your company is launching a new internal application that must run in a secure, controlled environment on Google Cloud. To ensure repeatability, compliance, and rapid provisioning, the infrastructure must be created using **Google Cloud Deployment Manager**.

### **You are required to design and deploy the following infrastructure using Deployment Manager templates (YAML + Jinja/Python):**

---

## **📌 Infrastructure Requirements**

### **1. Network Setup**

- Create a **custom VPC** named `corp-app-vpc`.
- Disable automatic subnet creation.
- Create one regional subnet:

  - Name: `corp-subnet-1`
  - Region: `us-central1`
  - CIDR: `10.20.0.0/24`

- Add a **firewall rule** allowing:

  - SSH (22) only from a specific CIDR: `203.0.113.0/24`
  - HTTP (80) from anywhere

---

### **2. Compute Layer**

- Deploy a **Compute Engine VM** named `app-web-1`
- Machine type: `e2-medium`
- Zone: `us-central1-a`
- OS Image: `debian-cloud/debian-12`
- Attach it to the subnet created above
- Add a startup script that:

  - Installs NGINX
  - Displays “Deployment Manager Demo” on the homepage

---

### **3. Template Requirements**

Use a modular Deployment Manager structure:

```
deployment/
  ├── config.yaml
  ├── vpc-template.jinja
  ├── firewall-template.jinja
  └── vm-template.jinja
```

- **vpc-template.jinja** → Creates VPC + Subnet
- **firewall-template.jinja** → Creates firewall rules
- **vm-template.jinja** → Creates compute instance

---

### **4. Deployment Requirements**

- You must create the deployment using:

```
gcloud deployment-manager deployments create dm-demo --config=config.yaml
```

- You must support **update** flows (modify VM size, firewall) via:

```
gcloud deployment-manager deployments update dm-demo --config=config.yaml
```

---

## **🎯 Goal**

Demonstrate how Google Cloud Deployment Manager can:

- Use reusable templates
- Implement repeatable infra via IaC
- Manage updates to existing deployments
- Enforce clean separation of networking, compute, and rules
- Bootstrap a working web server instantly from DM config
