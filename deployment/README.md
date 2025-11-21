# 🚀 Google Cloud Deployment Manager - Secure Web Application Stack

This project demonstrates Infrastructure as Code (IaC) using Google Cloud Deployment Manager to provision a secure web application infrastructure with modular, reusable templates.

## 📋 Overview

This deployment creates:
- **Custom VPC** with a regional subnet
- **Firewall rules** for controlled SSH and public HTTP access
- **Compute Engine VM** running Debian 12 with NGINX pre-installed

## 🏗️ Architecture

```
corp-app-vpc (Custom VPC)
│
├── corp-subnet-1 (10.20.0.0/24) - us-central1
│   └── app-web-1 (e2-medium VM)
│       └── NGINX Web Server
│
└── Firewall Rules
    ├── SSH (22) from 203.0.113.0/24 only
    └── HTTP (80) from anywhere
```

## 📁 Project Structure

```
deployment/
├── config.yaml              # Main orchestration file
├── vpc-template.jinja       # VPC and subnet template
├── firewall-template.jinja  # Firewall rules template
├── vm-template.jinja        # Compute instance template
└── README.md               # This file
```

## 🔧 Prerequisites

1. **Google Cloud Project** with billing enabled
2. **gcloud CLI** installed and authenticated
3. **Required APIs enabled:**
   ```bash
   gcloud services enable deploymentmanager.googleapis.com
   gcloud services enable compute.googleapis.com
   ```
4. **Sufficient IAM permissions:**
   - Deployment Manager Editor
   - Compute Admin
   - Service Account User

## 🚀 Deployment Instructions

### 1. Set Your GCP Project

```bash
# Set your project ID
export PROJECT_ID="your-project-id"
gcloud config set project $PROJECT_ID
```

### 2. Navigate to Deployment Directory

```bash
cd deployment
```

### 3. Create the Deployment

```bash
gcloud deployment-manager deployments create dm-demo --config=config.yaml
```

**This will create:**
- VPC: `corp-app-vpc`
- Subnet: `corp-subnet-1`
- Firewall Rules: SSH (restricted) + HTTP (open)
- VM Instance: `app-web-1` with NGINX

### 4. Monitor Deployment

```bash
# Check deployment status
gcloud deployment-manager deployments describe dm-demo

# List all resources
gcloud deployment-manager resources list --deployment dm-demo
```

### 5. Get VM External IP

```bash
# Get the external IP address
gcloud compute instances describe app-web-1 \
  --zone=us-central1-a \
  --format="get(networkInterfaces[0].accessConfigs[0].natIP)"
```

### 6. Access the Web Application

Open your browser and navigate to:
```
http://[EXTERNAL_IP]
```

You should see: **"🚀 Deployment Manager Demo"**

## 🔄 Updating the Deployment

### Update VM Machine Type

1. Edit `config.yaml` and change the `machineType`:
   ```yaml
   machineType: e2-standard-2  # Changed from e2-medium
   ```

2. Apply the update:
   ```bash
   gcloud deployment-manager deployments update dm-demo --config=config.yaml
   ```

### Update Firewall Rules

1. Edit `config.yaml` or the template to modify firewall rules
2. Run the update command above

**Note:** Some changes may require resource recreation. Deployment Manager will handle this automatically.

## 🧪 Testing

### Test SSH Access (from allowed CIDR)

```bash
# SSH should work only from 203.0.113.0/24
gcloud compute ssh app-web-1 --zone=us-central1-a
```

### Test HTTP Access

```bash
# Test from anywhere
curl http://[EXTERNAL_IP]
```

### Verify NGINX Status

```bash
gcloud compute ssh app-web-1 --zone=us-central1-a --command="sudo systemctl status nginx"
```

## 🔍 Viewing Outputs

```bash
# View all outputs (IPs, resource links, etc.)
gcloud deployment-manager deployments describe dm-demo --format="value(outputs)"
```

## 📊 Monitoring & Logs

### View Deployment Operations

```bash
gcloud deployment-manager operations list --filter="targetLink:dm-demo"
```

### Check VM Serial Port Output

```bash
gcloud compute instances get-serial-port-output app-web-1 --zone=us-central1-a
```

### View Startup Script Logs

```bash
gcloud compute ssh app-web-1 --zone=us-central1-a --command="cat /var/log/startup-script.log"
```

## 🧹 Cleanup

### Delete the Entire Deployment

```bash
gcloud deployment-manager deployments delete dm-demo
```

**This will remove:**
- VM instance
- Firewall rules
- Subnet
- VPC

**Warning:** This action is irreversible. Make sure to backup any data before deletion.

### Delete Specific Resources (Not Recommended)

```bash
# If you need to delete specific resources
gcloud deployment-manager resources delete [RESOURCE_NAME] --deployment=dm-demo
```

## 🎯 Key Features Demonstrated

✅ **Modular Templates** - Separate Jinja templates for VPC, Firewall, and VM
✅ **Reusability** - Templates can be parameterized and reused
✅ **Dependencies** - VM depends on network resources
✅ **Infrastructure as Code** - Version-controlled, repeatable deployments
✅ **Update Management** - Support for in-place updates
✅ **Outputs** - Easy access to deployed resource information
✅ **Security** - Restricted SSH, isolated network
✅ **Automation** - VM bootstrapped with startup script

## 🔐 Security Best Practices

1. **SSH Access** - Restricted to specific CIDR (203.0.113.0/24)
2. **Service Account** - Uses default compute service account with minimal scopes
3. **Network Isolation** - Custom VPC with controlled subnet
4. **Firewall Logging** - Enabled for audit trails
5. **Private IP** - VM has both internal and external IPs

## 🛠️ Customization

### Change Region/Zone

Edit `config.yaml`:
```yaml
region: us-east1        # Change region
zone: us-east1-b        # Change zone
```

### Change VM Size

Edit `config.yaml`:
```yaml
machineType: e2-standard-2  # or n1-standard-1, n2-standard-2, etc.
```

### Change OS Image

Edit `config.yaml`:
```yaml
image: ubuntu-os-cloud/ubuntu-2004-lts  # Ubuntu instead of Debian
```

### Modify Startup Script

Edit `vm-template.jinja` and update the `startup-script` metadata section.

## 📚 Resources

- [Deployment Manager Documentation](https://cloud.google.com/deployment-manager/docs)
- [Jinja Template Reference](https://cloud.google.com/deployment-manager/docs/configuration/templates/use-jinja)
- [Supported Resource Types](https://cloud.google.com/deployment-manager/docs/configuration/supported-resource-types)
- [Best Practices](https://cloud.google.com/deployment-manager/docs/best-practices)

## 🐛 Troubleshooting

### Deployment Fails

```bash
# Check operation details
gcloud deployment-manager operations describe [OPERATION_ID]

# View deployment manifest
gcloud deployment-manager manifests describe [MANIFEST_NAME] --deployment=dm-demo
```

### VM Not Accessible

```bash
# Check firewall rules
gcloud compute firewall-rules list --filter="network:corp-app-vpc"

# Check VM status
gcloud compute instances describe app-web-1 --zone=us-central1-a
```

### Startup Script Issues

```bash
# View serial port output for startup script logs
gcloud compute instances get-serial-port-output app-web-1 --zone=us-central1-a
```

## 📝 License

This is a demonstration project for educational purposes.

## 👥 Contributing

This is a reference implementation. Feel free to customize and extend based on your requirements.

---

**Built with ❤️ using Google Cloud Deployment Manager**

