# 🚀 Google Cloud Deployment Manager - IaC Project

Automated provisioning of a secure web application stack using Google Cloud Deployment Manager with modular Jinja templates.

## 📖 Project Overview

This project demonstrates Infrastructure as Code (IaC) best practices using Google Cloud Deployment Manager to create a production-ready, secure web application infrastructure with:

- **Custom VPC networking** with controlled subnet configuration
- **Security-first firewall rules** with restricted SSH and public HTTP access
- **Automated compute deployment** with NGINX web server
- **Modular, reusable templates** using Jinja templating
- **Update support** for infrastructure changes
- **Complete documentation** and deployment automation

## 🎯 What Gets Deployed

```
Google Cloud Platform
│
└── corp-app-vpc (Custom VPC)
    │
    ├── corp-subnet-1 (10.20.0.0/24, us-central1)
    │   └── app-web-1 (e2-medium, Debian 12)
    │       └── NGINX Web Server with custom page
    │
    └── Firewall Rules
        ├── SSH (port 22) ← 203.0.113.0/24 only
        └── HTTP (port 80) ← 0.0.0.0/0
```

## 📁 Project Structure

```
iac_gcp_deployment_manager/
│
├── spec.md                         # Original requirements specification
├── README.md                       # This file
├── .gitignore                      # Git ignore rules
│
└── deployment/                     # Deployment Manager templates
    ├── config.yaml                 # Main configuration file
    ├── vpc-template.jinja          # VPC and subnet template
    ├── firewall-template.jinja     # Firewall rules template
    ├── vm-template.jinja           # Compute instance template
    ├── deploy.sh                   # Automated deployment script
    └── README.md                   # Detailed deployment guide
```

## 🚀 Quick Start

### Prerequisites

1. **Google Cloud Project** with billing enabled
2. **gcloud CLI** installed and configured
3. Required permissions (Deployment Manager Editor, Compute Admin)

### Option 1: Using the Automated Script (Recommended)

```bash
cd deployment
./deploy.sh create
```

The script will:

- ✅ Check prerequisites
- ✅ Enable required APIs
- ✅ Create the deployment
- ✅ Display access information

### Option 2: Manual Deployment

```bash
# Navigate to deployment directory
cd deployment

# Enable required APIs
gcloud services enable deploymentmanager.googleapis.com
gcloud services enable compute.googleapis.com

# Create deployment
gcloud deployment-manager deployments create dm-demo --config=config.yaml

# Get external IP
gcloud compute instances describe app-web-1 \
  --zone=us-central1-a \
  --format="get(networkInterfaces[0].accessConfigs[0].natIP)"

# Access the web app
# Visit: http://[EXTERNAL_IP]
```

## 🔄 Managing the Deployment

### Update Infrastructure

```bash
# Edit config.yaml to change parameters
vi deployment/config.yaml

# Apply updates
./deploy.sh update
# OR
gcloud deployment-manager deployments update dm-demo --config=config.yaml
```

### View Deployment Info

```bash
./deploy.sh info
```

### Delete Deployment

```bash
./deploy.sh delete
# OR
gcloud deployment-manager deployments delete dm-demo
```

## 🎨 Key Features

### ✨ Infrastructure as Code

- Version-controlled infrastructure
- Repeatable deployments
- Consistent environments

### 🔧 Modular Design

- Separate templates for network, security, and compute
- Reusable components
- Easy to extend and customize

### 🔐 Security Built-In

- Restricted SSH access (CIDR-based)
- Custom VPC with isolated subnets
- Firewall logging enabled
- Minimal service account permissions

### 🚦 Automation

- Startup script installs and configures NGINX
- Custom homepage with deployment info
- Automatic dependency management
- Rollback on errors

### 📊 Observability

- Detailed outputs (IPs, resource links)
- Deployment status tracking
- Resource monitoring

## 📚 Template Details

### VPC Template (`vpc-template.jinja`)

- Creates custom VPC with manual subnet mode
- Regional subnet with private Google access
- Parameterized for reusability

### Firewall Template (`firewall-template.jinja`)

- SSH rule with source CIDR restriction
- HTTP rule for public access
- Logging enabled for compliance

### VM Template (`vm-template.jinja`)

- Debian 12 base image
- e2-medium machine type
- NGINX installation via startup script
- Custom HTML homepage
- Labels for organization

### Configuration (`config.yaml`)

- Orchestrates all templates
- Defines resource dependencies
- Exports useful outputs
- Single source of truth

## 🛠️ Customization Examples

### Change Region/Zone

```yaml
# In config.yaml
region: us-east1
zone: us-east1-b
```

### Change VM Size

```yaml
# In config.yaml
machineType: e2-standard-2
```

### Change SSH Access

```yaml
# In config.yaml
sshSourceCidr: 198.51.100.0/24
```

### Use Ubuntu Instead of Debian

```yaml
# In config.yaml
image: ubuntu-os-cloud/ubuntu-2204-lts
```

## 📖 Documentation

- **[deployment/README.md](deployment/README.md)** - Comprehensive deployment guide with troubleshooting
- **[spec.md](spec.md)** - Original requirements and specifications
- **[deploy.sh](deployment/deploy.sh)** - Automated deployment script with interactive menu

## 🧪 Testing the Deployment

### Verify Web Server

```bash
# Get the external IP
EXTERNAL_IP=$(gcloud compute instances describe app-web-1 \
  --zone=us-central1-a \
  --format="get(networkInterfaces[0].accessConfigs[0].natIP)")

# Test HTTP access
curl http://$EXTERNAL_IP

# Or open in browser
open http://$EXTERNAL_IP  # macOS
xdg-open http://$EXTERNAL_IP  # Linux
```

### Verify SSH Access

```bash
# SSH to the instance
gcloud compute ssh app-web-1 --zone=us-central1-a

# Check NGINX status
sudo systemctl status nginx

# View startup script logs
cat /var/log/startup-script.log
```

### Verify Firewall Rules

```bash
# List firewall rules
gcloud compute firewall-rules list --filter="network:corp-app-vpc"
```

## 🐛 Troubleshooting

### Deployment Fails

```bash
# Check operation details
gcloud deployment-manager operations list

# View manifest
gcloud deployment-manager manifests describe [MANIFEST] --deployment=dm-demo
```

### Can't Access Web Server

1. Check if VM is running:

   ```bash
   gcloud compute instances describe app-web-1 --zone=us-central1-a
   ```

2. Check firewall rules:

   ```bash
   gcloud compute firewall-rules list --filter="network:corp-app-vpc"
   ```

3. Check startup script logs:
   ```bash
   gcloud compute instances get-serial-port-output app-web-1 --zone=us-central1-a
   ```

## 📈 Best Practices Demonstrated

✅ **Separation of Concerns** - Modular templates for different infrastructure layers
✅ **Parameterization** - Templates accept parameters for flexibility
✅ **Dependency Management** - Proper resource dependencies defined
✅ **Output Values** - Important information exported for easy access
✅ **Error Handling** - Automatic rollback on deployment failures
✅ **Security First** - Restricted access and network isolation
✅ **Documentation** - Comprehensive guides and inline comments
✅ **Automation** - Scripts for common operations

## 🔗 Resources

- [Google Cloud Deployment Manager Docs](https://cloud.google.com/deployment-manager/docs)
- [Jinja Templating Guide](https://cloud.google.com/deployment-manager/docs/configuration/templates/use-jinja)
- [Supported Resource Types](https://cloud.google.com/deployment-manager/docs/configuration/supported-resource-types)
- [Best Practices](https://cloud.google.com/deployment-manager/docs/best-practices)

## 💡 Use Cases

This project is perfect for:

- **Learning IaC** concepts with Google Cloud
- **POC/Demo** environments that need quick provisioning
- **Development** environments with consistent setup
- **Template Library** as a starting point for larger projects
- **Interview Preparation** for cloud/DevOps roles
- **Training** teams on Deployment Manager

## 📝 License

This project is provided as-is for educational and demonstration purposes.

## 🤝 Contributing

Feel free to fork, modify, and extend this project for your needs. Suggestions and improvements are welcome!

## ⚠️ Important Notes

- **Costs**: Running this infrastructure will incur GCP costs (compute, networking)
- **Security**: The SSH source CIDR (203.0.113.0/24) is a documentation range; update it to your actual IP range
- **Production Use**: This is a demo; additional hardening recommended for production
- **Cleanup**: Remember to delete the deployment when done to avoid unnecessary charges

---

**Built with ❤️ using Google Cloud Deployment Manager**

_Last Updated: November 2025_
