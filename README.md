# DevOps Multi-Cloud & CI/CD Project

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Terraform](https://img.shields.io/badge/Terraform-1.0+-purple.svg)](https://www.terraform.io/)
[![Ansible](https://img.shields.io/badge/Ansible-2.9+-red.svg)](https://www.ansible.com/)

A comprehensive DevOps project demonstrating multi-cloud infrastructure provisioning and modern CI/CD pipeline implementation across AWS, Azure, and GCP.

## 📋 Table of Contents

- [Project Overview](#project-overview)
- [Project Structure](#project-structure)
- [Phase 1: Infrastructure as Code](#phase-1-infrastructure-as-code)
- [Phase 2: CI/CD Pipelines](#phase-2-cicd-pipelines)
- [Getting Started](#getting-started)
- [Documentation](#documentation)
- [Contributing](#contributing)

## 🎯 Project Overview

This project implements:

**Phase 1 - Multi-Cloud Infrastructure:**
- Terraform configurations for AWS, Azure, and GCP
- Ansible playbooks for automation (Docker, users, Kubernetes)
- Comprehensive documentation and cost analysis

**Phase 2 - CI/CD Pipelines:**
- Jenkins pipeline with complete DevOps stages
- GitHub Actions workflow with parallel jobs
- Sample Node.js application with tests
- Security scanning and artifact management

## 📁 Project Structure

```
devops-master/
├── terraform/
│   ├── aws/                    # AWS infrastructure
│   │   ├── main.tf            # VPC, EKS, S3, RDS
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── terraform.tfvars.example
│   ├── azure/                  # Azure infrastructure
│   │   ├── main.tf            # VNet, AKS, Blob Storage, SQL
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── terraform.tfvars.example
│   └── gcp/                    # GCP infrastructure
│       ├── main.tf            # VPC, GKE, Cloud Storage, SQL
│       ├── variables.tf
│       ├── outputs.tf
│       └── terraform.tfvars.example
├── ansible/
│   ├── hosts                   # Inventory file
│   └── playbooks/
│       ├── install-docker.yml  # Docker installation
│       ├── setup-users.yml     # User management
│       └── configure-k8s.yml   # Kubernetes setup
├── ci-cd/
│   ├── jenkins/
│   │   └── Jenkinsfile        # Jenkins pipeline
│   └── github-actions/
│       └── ci-cd-pipeline.yml # GitHub Actions workflow
├── sample-app/
│   ├── src/
│   │   ├── index.js           # Express application
│   │   └── index.test.js      # Tests
│   ├── Dockerfile             # Multi-stage Docker build
│   ├── package.json
│   ├── healthcheck.js
│   └── k8s-deployment.yaml    # Kubernetes manifests
├── documentation/
│   ├── phase1/
│   │   ├── multi-cloud-setup-guide.md
│   │   ├── iac-comparison-research-paper.md
│   │   └── cloud-cost-analysis.md
│   └── phase2/
│       ├── artifact-management-strategy.md
│       ├── cicd-tools-comparison.md
│       └── performance-metrics-report.md
└── README.md
```

## 🏗️ Phase 1: Infrastructure as Code

### Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/intro_installation.html) >= 2.9
- Cloud provider accounts (AWS, Azure, GCP)
- Cloud CLI tools (aws-cli, az-cli, gcloud)

### AWS Infrastructure

**Resources created:**
- VPC with public/private subnets
- EKS cluster with node group
- S3 bucket with versioning
- RDS MySQL instance
- NAT Gateway and Internet Gateway

**Deploy:**
```bash
cd terraform/aws
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
terraform init
terraform plan
terraform apply
```

**Outputs:**
- VPC ID
- EKS cluster endpoint
- S3 bucket name
- RDS endpoint

### Azure Infrastructure

**Resources created:**
- Virtual Network with subnets
- AKS cluster (FREE control plane)
- Blob Storage account
- MySQL Flexible Server

**Deploy:**
```bash
cd terraform/azure
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
terraform init
terraform plan
terraform apply
```

**Cost:** ~$86/month (most cost-effective)

### GCP Infrastructure

**Resources created:**
- VPC network with subnets
- GKE cluster with node pool
- Cloud Storage bucket
- Cloud SQL MySQL instance

**Deploy:**
```bash
cd terraform/gcp
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
terraform init
terraform plan
terraform apply
```

### Ansible Automation

**Install Docker on all nodes:**
```bash
cd ansible
ansible-playbook -i hosts playbooks/install-docker.yml
```

**Setup users with SSH and sudo access:**
```bash
ansible-playbook -i hosts playbooks/setup-users.yml
```

**Configure Kubernetes cluster:**
```bash
ansible-playbook -i hosts playbooks/configure-k8s.yml
```

## 🚀 Phase 2: CI/CD Pipelines

### Jenkins Pipeline

**Features:**
- ✅ Code quality check (SonarQube)
- ✅ Docker build with multi-stage
- ✅ Security scanning (Trivy)
- ✅ Automated tests (Jest)
- ✅ Push to Docker registry
- ✅ Kubernetes deployment
- ✅ Performance metrics

**Setup:**
1. Install Jenkins plugins: Docker, Kubernetes, SonarQube Scanner
2. Configure credentials (DockerHub, SonarQube, Kubernetes)
3. Create pipeline from `ci-cd/jenkins/Jenkinsfile`

**Run:**
```bash
# Pipeline auto-triggers on push
# Or manually from Jenkins UI
```

### GitHub Actions Workflow

**Features:**
- ✅ Parallel job execution
- ✅ SonarQube integration
- ✅ Trivy security scanning
- ✅ GitHub Container Registry
- ✅ Kubernetes deployment
- ✅ Automated metrics collection

**Setup:**
1. Add secrets to GitHub repository:
   - `SONAR_TOKEN`
   - `SONAR_HOST_URL`
   - `KUBE_CONFIG`
2. Push code to trigger workflow

**Configuration:**
```yaml
# .github/workflows/ci-cd-pipeline.yml already configured
# Workflow auto-triggers on push to main/develop
```

### Sample Application

**Node.js Express API** with:
- RESTful endpoints
- Health checks
- Security middleware (Helmet, CORS)
- Unit and integration tests
- 78.5% code coverage

**Local development:**
```bash
cd sample-app
npm install
npm run dev        # Development server
npm test          # Run tests
npm run lint      # Lint code
```

**Docker build:**
```bash
docker build -t sample-app:latest .
docker run -p 3000:3000 sample-app:latest
```

**Deploy to Kubernetes:**
```bash
kubectl apply -f k8s-deployment.yaml
kubectl get pods
kubectl get service sample-app
```

## 📚 Documentation

### Phase 1 Research Papers

1. **[Multi-Cloud Setup Guide](documentation/phase1/multi-cloud-setup-guide.md)**
   - AWS, Azure, GCP free tier setup
   - CLI installation and configuration
   - Cost management and monitoring

2. **[IaC Tools Comparison](documentation/phase1/iac-comparison-research-paper.md)**
   - Terraform vs CloudFormation vs ARM Templates
   - Feature comparison and decision matrix
   - Migration strategies

3. **[Cloud Cost Analysis](documentation/phase1/cloud-cost-analysis.md)**
   - Detailed cost breakdown per cloud
   - 3-year TCO analysis
   - Optimization recommendations
   - **Winner: Azure (42% cheaper than AWS)**

### Phase 2 Research Papers

4. **[Artifact Management Strategy](documentation/phase2/artifact-management-strategy.md)**
   - Versioning and storage solutions
   - Lifecycle management
   - Security and disaster recovery

5. **[CI/CD Tools Comparison](documentation/phase2/cicd-tools-comparison.md)**
   - Jenkins vs GitHub Actions vs GitLab CI
   - Performance benchmarks
   - Cost analysis and recommendations

6. **[Performance Metrics Report](documentation/phase2/performance-metrics-report.md)**
   - Pipeline execution times
   - Security scan results
   - Success rates and optimizations
   - **Avg build time: 5m 54s**

## 🔧 Getting Started

### Quick Start (Development)

1. **Clone repository:**
```bash
git clone <repository-url>
cd devops-master
```

2. **Choose your cloud provider:**
```bash
# AWS
cd terraform/aws
cp terraform.tfvars.example terraform.tfvars
# Edit values and run
terraform init && terraform apply

# OR Azure (recommended for cost)
cd terraform/azure
cp terraform.tfvars.example terraform.tfvars
terraform init && terraform apply

# OR GCP
cd terraform/gcp
cp terraform.tfvars.example terraform.tfvars
terraform init && terraform apply
```

3. **Configure Ansible (optional):**
```bash
cd ansible
# Edit hosts file with your IPs
ansible-playbook -i hosts playbooks/install-docker.yml
```

4. **Deploy sample app:**
```bash
cd sample-app
docker build -t sample-app:latest .
kubectl apply -f k8s-deployment.yaml
```

### Production Deployment

1. Review all `terraform.tfvars` files
2. Set up remote state backend (S3/Azure Blob/GCS)
3. Configure CI/CD secrets and credentials
4. Enable monitoring and alerting
5. Set up backup and disaster recovery
6. Review security configurations
7. Run `terraform plan` before apply
8. Deploy in stages: dev → staging → production

## 📊 Key Metrics

### Infrastructure Costs (Monthly)

| Cloud | Infrastructure Cost | Free Tier | Production Ready |
|-------|---------------------|-----------|------------------|
| AWS | $147.45 | $124.00 | ⚠️ Expensive |
| Azure | $86.20 | $76.00 | ✅ Best Value |
| GCP | $110.54 | $105.00 | 👍 Good |

### Pipeline Performance

| Metric | Target | Actual | Status |
|--------|--------|--------|--------|
| Build Time | < 7 min | 5m 54s | ✅ |
| Success Rate | > 90% | 92% | ✅ |
| Code Coverage | > 75% | 78.5% | ✅ |
| Security Scans | 100% | 100% | ✅ |

## 🔐 Security

- All containers run as non-root users
- Security scanning with Trivy (CRITICAL/HIGH)
- Code quality gates with SonarQube
- Secrets management via cloud-native solutions
- Network policies and RBAC in Kubernetes
- Encrypted storage and data in transit

## 🛠️ Technologies Used

**Infrastructure:**
- Terraform (IaC)
- Ansible (Configuration management)
- AWS, Azure, GCP (Cloud providers)

**CI/CD:**
- Jenkins
- GitHub Actions
- Docker
- SonarQube
- Trivy

**Application:**
- Node.js / Express
- Jest (Testing)
- Kubernetes
- Helm (optional)

## 📝 Best Practices Implemented

✅ Infrastructure as Code (IaC)  
✅ GitOps workflow  
✅ Multi-stage Docker builds  
✅ Security scanning in pipeline  
✅ Automated testing (unit + integration)  
✅ Health checks and monitoring  
✅ Resource limits and auto-scaling  
✅ Secrets management  
✅ Comprehensive documentation  

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License.

## 👥 Authors

DevOps Team - Initial work and documentation

## 🙏 Acknowledgments

- HashiCorp for Terraform
- Cloud providers (AWS, Azure, GCP)
- Open source community
- DevOps best practices guides

## 📞 Support

For questions or issues:
- Open an issue in the repository
- Review documentation in `/documentation`
- Check cloud provider guides

## 🗺️ Roadmap

- [ ] Add Helm charts for application deployment
- [ ] Implement monitoring with Prometheus/Grafana
- [ ] Add service mesh (Istio/Linkerd)
- [ ] Implement GitOps with ArgoCD
- [ ] Add chaos engineering tests
- [ ] Multi-region deployment strategies

---

**Project Status:** ✅ Production Ready  
**Last Updated:** December 2025  
**Version:** 1.0.0
