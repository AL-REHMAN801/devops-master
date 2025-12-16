# Multi-Cloud Setup Guide: AWS, Azure, and GCP Free Tier

## Table of Contents
1. [AWS Free Tier Setup](#aws-free-tier-setup)
2. [Azure Free Tier Setup](#azure-free-tier-setup)
3. [GCP Free Tier Setup](#gcp-free-tier-setup)
4. [Post-Setup Configuration](#post-setup-configuration)

---

## AWS Free Tier Setup

### Prerequisites
- Valid email address
- Credit/debit card for verification
- Phone number for SMS verification

### Step-by-Step Guide

#### 1. Create AWS Account
1. Visit [aws.amazon.com/free](https://aws.amazon.com/free)
2. Click "Create a Free Account"
3. Enter your email address and AWS account name
4. Choose "Personal" account type
5. Fill in contact information
6. Provide payment information (no charges for free tier usage)
7. Verify your identity via phone call or SMS
8. Choose the "Basic Support - Free" plan

#### 2. Configure AWS CLI
```bash
# Install AWS CLI
# Windows (using installer)
msiexec.exe /i https://awscli.amazonaws.com/AWSCLIV2.msi

# Linux
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

# Configure AWS CLI
aws configure
# Enter: Access Key ID
# Enter: Secret Access Key
# Enter: Default region (e.g., us-east-1)
# Enter: Default output format (json)
```

#### 3. Create IAM User for Terraform
1. Log into AWS Console
2. Navigate to IAM → Users → Add User
3. User name: `terraform-user`
4. Access type: Programmatic access
5. Attach policies: `AdministratorAccess` (for testing; use least privilege in production)
6. Download credentials CSV file
7. Save Access Key ID and Secret Access Key

#### 4. Free Tier Resources Available
- **EC2**: 750 hours/month of t2.micro instances
- **S3**: 5 GB standard storage
- **RDS**: 750 hours/month of db.t2.micro
- **EKS**: Control plane is NOT free ($0.10/hour)
- **VPC**: No additional charge

#### 5. Cost Management Setup
1. Enable billing alerts in AWS Billing Console
2. Set budget limits (e.g., $10/month)
3. Create CloudWatch billing alarms

---

## Azure Free Tier Setup

### Prerequisites
- Microsoft account or create new one
- Credit/debit card for verification
- Phone number for SMS verification

### Step-by-Step Guide

#### 1. Create Azure Account
1. Visit [azure.microsoft.com/free](https://azure.microsoft.com/free)
2. Click "Start free"
3. Sign in with Microsoft account or create new
4. Fill in your information
5. Verify identity by phone
6. Verify identity by card (no charges for free services)
7. Agree to terms and click "Sign up"

#### 2. Install Azure CLI
```bash
# Windows (using MSI installer)
# Download from https://aka.ms/installazurecliwindows

# Linux
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash

# Login to Azure
az login

# Set default subscription
az account set --subscription "Your Subscription Name"
```

#### 3. Create Service Principal for Terraform
```bash
# Create service principal
az ad sp create-for-rbac --name "terraform-sp" --role="Contributor" --scopes="/subscriptions/YOUR_SUBSCRIPTION_ID"

# Output will include:
# - appId (client_id)
# - password (client_secret)
# - tenant (tenant_id)
```

#### 4. Free Tier Resources Available
- **Virtual Machines**: 750 hours/month of B1S VM
- **Blob Storage**: 5 GB LRS storage
- **SQL Database**: 250 GB
- **AKS**: Free cluster management
- **Virtual Network**: 50 VNets

#### 5. Cost Management
1. Navigate to Cost Management + Billing
2. Set up budget alerts
3. Monitor spending in Azure Portal
4. Enable cost analysis

---

## GCP Free Tier Setup

### Prerequisites
- Google account
- Credit/debit card for verification
- Phone number for verification

### Step-by-Step Guide

#### 1. Create GCP Account
1. Visit [cloud.google.com/free](https://cloud.google.com/free)
2. Click "Get started for free"
3. Sign in with Google account
4. Choose country and agree to terms
5. Provide billing information
6. Get $300 credit for 90 days + Always Free tier

#### 2. Install Google Cloud SDK
```bash
# Windows
# Download from https://cloud.google.com/sdk/docs/install

# Linux
curl https://sdk.cloud.google.com | bash
exec -l $SHELL

# Initialize gcloud
gcloud init

# Authenticate
gcloud auth login

# Set default project
gcloud config set project YOUR_PROJECT_ID
```

#### 3. Create Service Account for Terraform
```bash
# Create service account
gcloud iam service-accounts create terraform-sa \
  --display-name="Terraform Service Account"

# Grant permissions
gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
  --member="serviceAccount:terraform-sa@YOUR_PROJECT_ID.iam.gserviceaccount.com" \
  --role="roles/editor"

# Create and download key
gcloud iam service-accounts keys create ~/terraform-key.json \
  --iam-account=terraform-sa@YOUR_PROJECT_ID.iam.gserviceaccount.com
```

#### 4. Enable Required APIs
```bash
gcloud services enable compute.googleapis.com
gcloud services enable container.googleapis.com
gcloud services enable sqladmin.googleapis.com
gcloud services enable storage-api.googleapis.com
```

#### 5. Free Tier Resources Available
- **Compute Engine**: 1 f1-micro instance/month
- **Cloud Storage**: 5 GB standard storage
- **Cloud SQL**: Not included in free tier
- **GKE**: $74.40/month for cluster (not free)
- **VPC**: Free

#### 6. Budget Alerts
1. Navigate to Billing → Budgets & alerts
2. Create budget with $10 threshold
3. Set up email notifications

---

## Post-Setup Configuration

### Security Best Practices

#### All Clouds
1. Enable Multi-Factor Authentication (MFA)
2. Use service accounts/IAM roles instead of root credentials
3. Implement least privilege access
4. Enable audit logging
5. Regularly rotate credentials

### Terraform Backend Setup

#### AWS S3 Backend
```bash
# Create S3 bucket for state
aws s3 mb s3://terraform-state-unique-name

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket terraform-state-unique-name \
  --versioning-configuration Status=Enabled
```

#### Azure Storage Backend
```bash
# Create resource group
az group create --name terraform-rg --location eastus

# Create storage account
az storage account create \
  --name terraformstate \
  --resource-group terraform-rg \
  --location eastus \
  --sku Standard_LRS

# Create container
az storage container create \
  --name tfstate \
  --account-name terraformstate
```

#### GCP Cloud Storage Backend
```bash
# Create bucket
gsutil mb gs://terraform-state-unique-name

# Enable versioning
gsutil versioning set on gs://terraform-state-unique-name
```

---

## Cost Monitoring Tips

### AWS
- Use AWS Cost Explorer
- Set up AWS Budgets
- Enable cost allocation tags
- Review "Free Tier Usage" in Billing Dashboard

### Azure
- Use Azure Cost Management
- Set spending limits
- Enable cost alerts
- Review cost analysis regularly

### GCP
- Use GCP Billing Reports
- Set budget alerts
- Enable committed use discounts
- Use pricing calculator for estimates

---

## Important Notes

⚠️ **WARNING**: Some services are NOT free:
- **AWS EKS**: Control plane costs $0.10/hour (~$73/month)
- **GCP GKE**: Cluster management ~$74.40/month
- **Azure AKS**: Free cluster management (only pay for nodes)

💡 **Recommendation**: 
- Start with Azure AKS for Kubernetes (free control plane)
- Use AWS and GCP for other services
- Always monitor costs daily
- Set strict budget limits
- Delete resources when not in use

---

## Next Steps

After completing the cloud setup:
1. Install Terraform: `terraform version`
2. Install Ansible: `pip install ansible`
3. Clone your infrastructure repository
4. Configure cloud credentials
5. Review and customize Terraform variables
6. Run `terraform plan` before applying
7. Monitor costs continuously

---

## Support Resources

- **AWS Support**: [aws.amazon.com/support](https://aws.amazon.com/support)
- **Azure Support**: [azure.microsoft.com/support](https://azure.microsoft.com/support)
- **GCP Support**: [cloud.google.com/support](https://cloud.google.com/support)

---

**Document Version**: 1.0  
**Last Updated**: December 2025  
**Maintained By**: DevOps Team
