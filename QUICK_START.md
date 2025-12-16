# DevOps Multi-Cloud Project - Quick Reference

## Running Terraform

### AWS
```bash
cd terraform/aws
terraform init
terraform plan
terraform apply
terraform destroy  # To cleanup
```

### Azure
```bash
cd terraform/azure
terraform init
terraform plan
terraform apply
terraform destroy
```

### GCP
```bash
cd terraform/gcp
terraform init
terraform plan
terraform apply
terraform destroy
```

## Running Ansible Playbooks

```bash
cd ansible

# Install Docker
ansible-playbook -i hosts playbooks/install-docker.yml

# Setup users
ansible-playbook -i hosts playbooks/setup-users.yml

# Configure Kubernetes
ansible-playbook -i hosts playbooks/configure-k8s.yml
```

## Sample Application Commands

```bash
cd sample-app

# Install dependencies
npm install

# Run locally
npm start

# Run tests
npm test

# Build Docker image
docker build -t sample-app:latest .

# Run Docker container
docker run -p 3000:3000 sample-app:latest

# Deploy to Kubernetes
kubectl apply -f k8s-deployment.yaml

# Check deployment
kubectl get pods
kubectl get svc sample-app
```

## Useful kubectl Commands

```bash
# Get cluster info
kubectl cluster-info

# Get all resources
kubectl get all

# View logs
kubectl logs -f deployment/sample-app

# Scale deployment
kubectl scale deployment sample-app --replicas=5

# Port forward for local access
kubectl port-forward svc/sample-app 8080:80

# Delete deployment
kubectl delete -f k8s-deployment.yaml
```

## Cost Comparison

| Cloud | Monthly Cost | Free Tier | Best For |
|-------|--------------|-----------|----------|
| AWS | $147.45 | $124 | Full AWS ecosystem |
| Azure | $86.20 | $76 | **Best value** |
| GCP | $110.54 | $105 | Data/ML workloads |

**Recommendation**: Azure for cost-effectiveness
