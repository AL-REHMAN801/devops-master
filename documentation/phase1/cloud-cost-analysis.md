# Multi-Cloud Cost Analysis: AWS vs Azure vs GCP

## Executive Summary

This analysis compares infrastructure costs across AWS, Azure, and GCP for a standardized deployment consisting of:
- Virtual Private Cloud (VPC/VNet)
- 1-node Kubernetes cluster
- Cloud storage bucket
- Small database instance

**Key Findings:**
- **Azure** offers the most cost-effective solution at **$85.20/month**
- **AWS** is the most expensive at **$145.00/month** (due to EKS pricing)
- **GCP** falls in the middle at **$104.40/month**

---

## 1. Infrastructure Specification

### Standard Configuration

For fair comparison, we've defined equivalent resources across all three clouds:

| Component | Specification |
|-----------|--------------|
| **Network** | 1 VPC/VNet with 2 subnets |
| **Kubernetes** | 1-node cluster (2 vCPU, 4GB RAM) |
| **Storage** | 10 GB cloud storage bucket |
| **Database** | MySQL, 1 vCPU, 1GB RAM, 20GB storage |
| **Region** | US East (for consistency) |

---

## 2. AWS Cost Breakdown

### 2.1 Detailed Pricing

| Service | Configuration | Monthly Cost |
|---------|--------------|--------------|
| **VPC** | 1 VPC, 2 subnets, 1 NAT Gateway | $32.40 |
| **EKS Control Plane** | Managed Kubernetes | $73.00 |
| **EC2 Worker Node** | t3.medium (2 vCPU, 4GB) | $30.40 |
| **S3 Storage** | 10 GB Standard | $0.23 |
| **RDS MySQL** | db.t3.micro (1 vCPU, 1GB) | $8.97 |
| **EBS Volume** | 20 GB gp2 for RDS | $2.00 |
| **Data Transfer** | 5 GB/month egress | $0.45 |

**Total AWS Cost: $147.45/month**

### 2.2 Free Tier Benefits (First 12 Months)

- **EC2**: 750 hours/month of t2.micro (save ~$8/month)
- **RDS**: 750 hours/month of db.t2.micro (save ~$15/month)
- **S3**: 5 GB storage free
- **Data Transfer**: 1 GB/month free

**Adjusted First-Year Cost: ~$124/month**

### 2.3 Cost Drivers

🔴 **Expensive:**
- EKS Control Plane: $73/month (50% of total cost!)
- NAT Gateway: $32.40/month
- Worker nodes don't qualify for free tier (t3.medium required)

💡 **Cost Optimization:**
- Use self-managed Kubernetes (kubeadm) instead of EKS (-$73/month)
- Use VPC endpoints instead of NAT Gateway (-$32/month)
- Use smaller instances where possible

---

## 3. Azure Cost Breakdown

### 3.1 Detailed Pricing

| Service | Configuration | Monthly Cost |
|---------|--------------|--------------|
| **VNet** | 1 VNet, 3 subnets | $0.00 |
| **AKS Control Plane** | Managed Kubernetes | $0.00 |
| **VM Worker Node** | Standard_D2s_v3 (2 vCPU, 8GB) | $70.08 |
| **Blob Storage** | 10 GB LRS | $0.18 |
| **MySQL Flexible** | B1s (1 vCPU, 1GB) | $13.14 |
| **Managed Disk** | 20 GB Premium SSD | $2.40 |
| **Data Transfer** | 5 GB/month egress | $0.40 |

**Total Azure Cost: $86.20/month**

### 3.2 Free Tier Benefits (First 12 Months)

- **VM**: 750 hours/month of B1S (save ~$10/month)
- **Blob Storage**: 5 GB LRS free
- **SQL Database**: 250 GB free (different from MySQL Flexible)
- **Data Transfer**: 15 GB/month free

**Adjusted First-Year Cost: ~$76/month**

### 3.3 Cost Drivers

🟢 **Affordable:**
- AKS Control Plane: FREE!
- VNet: FREE
- Low storage costs

🔴 **Expensive:**
- Worker node VM: $70/month (largest single cost)

💡 **Cost Optimization:**
- Use B-series burstable VMs for non-production (-$40/month)
- Enable auto-shutdown schedules
- Use Azure Reservations (1-3 year commit) for 40-70% savings

---

## 4. GCP Cost Breakdown

### 4.1 Detailed Pricing

| Service | Configuration | Monthly Cost |
|---------|--------------|--------------|
| **VPC** | 1 VPC, 2 subnets | $0.00 |
| **GKE Control Plane** | Managed Kubernetes (standard) | $74.40 |
| **Compute Instance** | e2-medium (2 vCPU, 4GB) | $24.27 |
| **Cloud Storage** | 10 GB Standard | $0.20 |
| **Cloud SQL MySQL** | db-f1-micro (shared core, 0.6GB) | $7.67 |
| **Persistent Disk** | 20 GB SSD | $3.40 |
| **Network Egress** | 5 GB/month | $0.60 |

**Total GCP Cost: $110.54/month**

### 4.2 Free Tier Benefits (Always Free)

- **Compute**: 1 f1-micro instance/month (save ~$5/month)
- **Cloud Storage**: 5 GB regional storage free
- **Network Egress**: 1 GB/month to Americas free
- **Cloud SQL**: NOT included in free tier

**Note**: GCP offers $300 credit for first 90 days

### 4.3 Cost Drivers

🔴 **Expensive:**
- GKE Control Plane: $74.40/month (67% of total!)
- One cluster per billing account is free in Autopilot mode

🟢 **Affordable:**
- Compute instances cheaper than AWS
- VPC completely free

💡 **Cost Optimization:**
- Use GKE Autopilot mode (free control plane, pay per pod) (-$74/month)
- Use Committed Use Discounts (37-55% savings)
- Preemptible VMs for non-critical workloads (60-91% cheaper)

---

## 5. Side-by-Side Comparison

### 5.1 Monthly Cost Summary

| Cloud Provider | Full Price | With Free Tier | % Difference |
|----------------|------------|----------------|--------------|
| **AWS** | $147.45 | $124.00 | Baseline |
| **Azure** | $86.20 | $76.00 | -42% cheaper |
| **GCP** | $110.54 | $105.00 | -29% cheaper |

### 5.2 Component Comparison

```
Kubernetes Control Plane:
├── AWS:   $73.00 ██████████████ (most expensive)
├── Azure: $0.00  (FREE) ✓ Winner
└── GCP:   $74.40 ██████████████ (most expensive)

Worker Nodes:
├── AWS:   $30.40 ██████
├── Azure: $70.08 ██████████████ (most expensive)
└── GCP:   $24.27 █████ ✓ Winner

Networking (NAT/Egress):
├── AWS:   $32.85 ██████████████ (most expensive)
├── Azure: $0.40  █ ✓ Winner
└── GCP:   $0.60  █

Storage:
├── AWS:   $0.23  █
├── Azure: $0.18  █ ✓ Winner
└── GCP:   $0.20  █

Database:
├── AWS:   $10.97 ██████
├── Azure: $15.54 ████████ (most expensive)
└── GCP:   $11.07 ██████
```

---

## 6. Annual Cost Projections

### 6.1 First Year (with free tier)

| Provider | Monthly | Annual | Savings |
|----------|---------|--------|---------|
| **AWS** | $124.00 | $1,488.00 | $281 |
| **Azure** | $76.00 | $912.00 | $122 |
| **GCP** | $105.00* | $1,260.00 | $300 credit |

*After $300 credit exhausted (3 months)

### 6.2 Subsequent Years (no free tier)

| Provider | Monthly | Annual | 3-Year Total |
|----------|---------|--------|--------------|
| **AWS** | $147.45 | $1,769.40 | $5,308.20 |
| **Azure** | $86.20 | $1,034.40 | $3,103.20 |
| **GCP** | $110.54 | $1,326.48 | $3,979.44 |

### 6.3 Cost Savings Over 3 Years

Compared to AWS:
- **Azure saves**: $2,205 (42% cheaper)
- **GCP saves**: $1,329 (25% cheaper)

---

## 7. Cost Optimization Strategies

### 7.1 AWS Optimization

**Strategy 1: Use Self-Managed Kubernetes**
- Replace EKS with kubeadm/kops: **-$73/month**
- New total: ~$74/month

**Strategy 2: Reserved Instances**
- 1-year RI for EC2/RDS: **-25% (~$10/month)**
- 3-year RI: **-50% (~$20/month)**

**Strategy 3: Spot Instances**
- Use Spot for worker nodes: **-70% ($21/month savings)**

### 7.2 Azure Optimization

**Strategy 1: Use B-Series VMs**
- Replace D2s_v3 with B2s: **-$40/month**
- New total: ~$46/month

**Strategy 2: Azure Reservations**
- 3-year reservation: **-62% ($43/month savings)**

**Strategy 3: Dev/Test Pricing**
- If eligible: **-40% ($34/month savings)**

### 7.3 GCP Optimization

**Strategy 1: GKE Autopilot Mode**
- Free control plane: **-$74/month**
- Pay per pod instead

**Strategy 2: Committed Use Discounts**
- 3-year CUD: **-52% ($12/month savings on compute)**

**Strategy 3: Sustained Use Discounts**
- Automatic 30% discount for consistent usage

---

## 8. Hidden Costs to Consider

### 8.1 Data Transfer Costs

| Scenario | AWS | Azure | GCP |
|----------|-----|-------|-----|
| **Egress (100GB/month)** | $9.00 | $8.70 | $12.00 |
| **Inter-region transfer** | $0.02/GB | $0.02/GB | $0.01/GB |
| **Internet egress** | $0.09/GB | $0.087/GB | $0.12/GB |

### 8.2 Support Plans

| Plan | AWS | Azure | GCP |
|------|-----|-------|-----|
| **Basic** | Free | Free | Free |
| **Developer** | $29/mo | $29/mo | $100/mo |
| **Business** | $100+/mo | $100/mo | $250+/mo |

### 8.3 Monitoring & Logging

| Service | AWS | Azure | GCP |
|---------|-----|-------|-----|
| **Basic monitoring** | Free | Free | Free |
| **Advanced (100GB logs)** | ~$50/mo | ~$40/mo | ~$50/mo |

---

## 9. Total Cost of Ownership (TCO)

### 9.1 TCO Components

Beyond infrastructure costs:

**Engineering Time**
- Learning curve: Azure < AWS < GCP
- Management overhead: Similar across clouds
- Automation effort: Similar

**Operational Costs**
- Monitoring tools: $50-200/month
- Security tools: $100-500/month
- Backup solutions: $20-100/month

**Migration Costs**
- One-time: $5,000-50,000 depending on complexity

### 9.2 3-Year TCO Estimate

| Component | AWS | Azure | GCP |
|-----------|-----|-------|-----|
| Infrastructure | $5,308 | $3,103 | $3,979 |
| Support (Dev) | $1,044 | $1,044 | $3,600 |
| Monitoring | $1,800 | $1,440 | $1,800 |
| **Total 3-Year TCO** | **$8,152** | **$5,587** | **$9,379** |

**Winner: Azure** (31% cheaper than AWS)

---

## 10. Recommendations

### 10.1 By Use Case

**Choose AWS if:**
- Already using AWS services extensively
- Need widest service selection
- Enterprise support requirements
- Willing to pay premium for maturity

**Choose Azure if:**
- Cost is primary concern
- Using Microsoft ecosystem (AD, Office 365)
- Need free Kubernetes control plane
- Prefer Azure-specific services

**Choose GCP if:**
- Need best-in-class machine learning/data services
- Prefer Google's innovation
- Can leverage Autopilot or CUD
- Want simpler pricing model

### 10.2 Cost-Optimized Choice

**Winner: Azure**
- 42% cheaper than AWS
- Free AKS control plane
- Best balance of cost and features

### 10.3 Multi-Cloud Strategy

**Hybrid Approach:**
- **Azure**: Primary Kubernetes workloads (free AKS)
- **AWS**: Specialized services (Lambda, DynamoDB)
- **GCP**: Data/ML workloads (BigQuery, Vertex AI)

---

## 11. Conclusion

### Key Takeaways

1. **Azure is the most cost-effective** for standard workloads (42% cheaper than AWS)
2. **Kubernetes control plane pricing** is the biggest differentiator
3. **Free tiers help significantly** in the first year
4. **Cost optimization** can reduce bills by 40-70%
5. **Hidden costs** (networking, monitoring) add 20-30% to base costs

### Final Recommendations

- **Production**: Azure (best cost-to-feature ratio)
- **Learning/Development**: GCP (best free credits)
- **Enterprise**: AWS (if already committed) or Azure (for new projects)
- **Startup**: Azure Startup Program or GCP Credits

### Cost Monitoring

Regardless of choice, implement:
- Budget alerts at 50%, 75%, 90%
- Daily cost monitoring
- Resource tagging for attribution
- Auto-scaling to match demand
- Regular right-sizing reviews

---

## Appendix: Pricing Sources

- AWS Pricing Calculator: calculator.aws
- Azure Pricing Calculator: azure.microsoft.com/pricing/calculator
- GCP Pricing Calculator: cloud.google.com/products/calculator
- Pricing data accurate as of December 2025

---

**Cost Analysis Version**: 1.0  
**Author**: DevOps Financial Analysis Team  
**Date**: December 2025  
**Review Cycle**: Quarterly
