# Artifact Management Strategy

## Executive Summary

This document defines the artifact management strategy for the DevOps CI/CD pipeline, covering artifact types, storage solutions, lifecycle management, versioning, and security practices.

**Key Decisions:**
- **Primary Registry**: Docker Hub / GitHub Container Registry (GHCR)
- **Artifact Repository**: JFrog Artifactory or Nexus Repository
- **Retention Policy**: 30 days for snapshots, indefinite for releases
- **Versioning**: Semantic versioning with Git commit SHA

---

## 1. Artifact Types

### 1.1 Container Images

**Format**: Docker images  
**Storage**: Docker Hub, GHCR, AWS ECR, Azure ACR, GCP GCR  
**Naming Convention**: `{registry}/{organization}/{app-name}:{version}`

Example:
```
ghcr.io/company/sample-app:1.2.3
ghcr.io/company/sample-app:1.2.3-abc123f
ghcr.io/company/sample-app:latest
```

### 1.2 Binary Artifacts

**Types**: JAR, WAR, zip, tar.gz  
**Storage**: Artifactory, Nexus, S3  
**Naming**: `{artifact-name}-{version}.{extension}`

### 1.3 Build Reports

**Types**: Test results, coverage reports, security scans  
**Storage**: Jenkins workspace, GitHub Artifacts  
**Retention**: 90 days

### 1.4 Configuration Files

**Types**: Kubernetes manifests, Helm charts, Terraform plans  
**Storage**: Git repository, Helm repository  
**Versioning**: Git tags

---

## 2. Storage Solutions

### 2.1 Container Registry Options

| Registry | Use Case | Cost | Retention |
|----------|----------|------|-----------|
| **Docker Hub** | Public images | Free (public) / $5/mo (private) | Unlimited |
| **GHCR** | GitHub integration | Free | Unlimited |
| **AWS ECR** | AWS deployments | $0.10/GB/mo | Configurable |
| **Azure ACR** | Azure deployments | $5/mo (Basic) | Configurable |
| **GCP GCR** | GCP deployments | $0.10/GB/mo | Configurable |

**Recommendation**: GHCR for cost-effectiveness and GitHub integration

### 2.2 Binary Artifact Repository

| Solution | License | Features | Cost |
|----------|---------|----------|------|
| **JFrog Artifactory** | Commercial/OSS | Universal, HA, replication | $98/mo+ |
| **Nexus Repository** | Commercial/OSS | Multi-format, proxy | Free (OSS) |
| **AWS S3** | Cloud | Simple, cheap | $0.023/GB |
| **Azure Blob** | Cloud | Integrated | $0.018/GB |

**Recommendation**: Nexus OSS for versatility, S3 for simplicity

---

## 3. Versioning Strategy

### 3.1 Semantic Versioning

**Format**: `MAJOR.MINOR.PATCH`

- **MAJOR**: Breaking changes
- **MINOR**: New features (backward compatible)
- **PATCH**: Bug fixes

Examples:
- `1.0.0` - Initial release
- `1.1.0` - New feature added
- `1.1.1` - Bug fix
- `2.0.0` - Breaking change

### 3.2 Image Tagging Strategy

**Multiple tags per image:**

```dockerfile
# Semantic version
ghcr.io/company/app:1.2.3

# Semantic version + commit SHA
ghcr.io/company/app:1.2.3-abc123f

# Major.Minor
ghcr.io/company/app:1.2

# Major
ghcr.io/company/app:1

# Branch name
ghcr.io/company/app:main

# Latest (production)
ghcr.io/company/app:latest
```

### 3.3 Automated Versioning

**Using Git Tags:**
```bash
# Tag in Git
git tag -a v1.2.3 -m "Release version 1.2.3"
git push origin v1.2.3

# CI pipeline extracts version
VERSION=$(git describe --tags --always)
```

**Using build number:**
```bash
# Jenkins
IMAGE_TAG="${BUILD_NUMBER}"

# GitHub Actions
IMAGE_TAG="${GITHUB_RUN_NUMBER}"
```

---

## 4. Lifecycle Management

### 4.1 Retention Policies

| Artifact Type | Development | Staging | Production |
|---------------|-------------|---------|------------|
| **Snapshot images** | 7 days | 30 days | N/A |
| **Release images** | 90 days | 1 year | Indefinite |
| **Test reports** | 30 days | 90 days | 1 year |
| **Security scans** | 90 days | 1 year | 2 years |

### 4.2 Cleanup Strategies

**Automated cleanup script:**
```bash
#!/bin/bash
# Delete Docker images older than 30 days

REGISTRY="ghcr.io/company"
REPO="sample-app"
DAYS=30

# List and delete old images
gh api \
  -H "Accept: application/vnd.github+json" \
  "/orgs/company/packages/container/${REPO}/versions" \
  --jq ".[] | select(.updated_at | fromdateiso8601 < (now - (${DAYS} * 86400))) | .id" \
  | xargs -I {} gh api \
    --method DELETE \
    -H "Accept: application/vnd.github+json" \
    "/orgs/company/packages/container/${REPO}/versions/{}"
```

### 4.3 Promotion Strategy

```
Development → Staging → Production
   (auto)        (manual)    (manual)
```

**Promotion process:**
1. Build creates `dev` tagged image
2. QA approval promotes to `staging`
3. Production approval promotes to `prod` and `latest`

---

## 5. Security Practices

### 5.1 Image Scanning

**Tools:**
- **Trivy**: Vulnerability scanning
- **Snyk**: Dependency analysis
- **Clair**: Container analysis

**Integration:**
```yaml
# GitHub Actions example
- name: Scan image
  uses: aquasecurity/trivy-action@master
  with:
    image-ref: ${{ env.DOCKER_IMAGE }}:${{ github.sha }}
    severity: 'CRITICAL,HIGH'
    exit-code: '1'  # Fail build on vulnerabilities
```

### 5.2 Image Signing

**Using Cosign (Sigstore):**
```bash
# Sign image
cosign sign ghcr.io/company/app:1.2.3

# Verify signature
cosign verify ghcr.io/company/app:1.2.3
```

### 5.3 Access Control

**Registry permissions:**
- **Developers**: Read from all, write to dev
- **CI/CD**: Read/write to all
- **Production**: Read-only from prod tagged images

**RBAC example (GHCR):**
```yaml
# GitHub team permissions
teams:
  - name: developers
    permission: read
  - name: ci-cd
    permission: write
  - name: production
    permission: admin
```

---

## 6. Disaster Recovery

### 6.1 Backup Strategy

**Registry replication:**
- Primary: GHCR
- Backup: AWS ECR (cross-region)

**Automated replication:**
```bash
#!/bin/bash
# Replicate to backup registry

SOURCE="ghcr.io/company/app"
DEST="123456789.dkr.ecr.us-east-1.amazonaws.com/company/app"

# Pull from source
docker pull ${SOURCE}:${TAG}

# Tag for destination
docker tag ${SOURCE}:${TAG} ${DEST}:${TAG}

# Push to destination
docker push ${DEST}:${TAG}
```

### 6.2 Recovery Procedures

**Recovery steps:**
1. Identify failed registry
2. Switch DNS to backup registry
3. Update CI/CD pipelines to use backup
4. Restore primary registry from backup
5. Re-establish replication

---

## 7. Monitoring and Metrics

### 7.1 Key Metrics

**Storage metrics:**
- Total storage used
- Storage growth rate
- Number of artifacts
- Storage cost

**Usage metrics:**
- Pull count per image
- Push frequency
- Failed pulls/pushes
- Authentication failures

### 7.2 Alerting

**Alert conditions:**
- Storage > 80% capacity
- Failed scans detected
- High-severity vulnerabilities found
- Unauthorized access attempts
- Registry unavailable

---

## 8. Implementation Plan

### Phase 1: Setup (Week 1)
- [ ] Configure GHCR organization
- [ ] Set up authentication tokens
- [ ] Create CI/CD integration
- [ ] Implement tagging strategy

### Phase 2: Automation (Week 2)
- [ ] Implement automated cleanup
- [ ] Configure vulnerability scanning
- [ ] Set up image signing
- [ ] Create promotion workflows

### Phase 3: Monitoring (Week 3)
- [ ] Configure metrics collection
- [ ] Set up alerting
- [ ] Create dashboards
- [ ] Document procedures

### Phase 4: Optimization (Ongoing)
- [ ] Review retention policies
- [ ] Optimize storage costs
- [ ] Improve scan coverage
- [ ] Enhance security

---

## 9. Best Practices

### 9.1 Do's

✅ Use semantic versioning  
✅ Tag images with multiple identifiers  
✅ Scan all images for vulnerabilities  
✅ Implement automated cleanup  
✅ Maintain separate dev/staging/prod registries  
✅ Use immutable tags for production  
✅ Sign production images  
✅ Monitor registry health  

### 9.2 Don'ts

❌ Don't use `latest` tag in production  
❌ Don't store secrets in images  
❌ Don't keep unlimited artifacts  
❌ Don't skip vulnerability scanning  
❌ Don't share registry credentials  
❌ Don't delete production artifacts without backup  
❌ Don't use mutable tags for releases  

---

## 10. Cost Optimization

### 10.1 Storage Optimization

**Strategies:**
- Use multi-stage builds (smaller images)
- Remove unnecessary layers
- Compress artifacts before storage
- Implement aggressive cleanup policies
- Use thin base images (Alpine, Distroless)

### 10.2 Cost Comparison

| Registry | 100GB Storage | 1TB Transfer | Total/Month |
|----------|---------------|--------------|-------------|
| **GHCR** | Free | Free | $0 |
| **Docker Hub** | $5 (Pro) | Free | $5 |
| **ECR** | $10 | $90 | $100 |
| **ACR** | $5 (Basic) | $5 | $10 |

**Winner**: GHCR (free for public and private)

---

## Conclusion

This artifact management strategy provides:
- **Clear versioning** for traceability
- **Automated lifecycle** management
- **Security scanning** at every stage
- **Cost-effective** storage solutions
- **Disaster recovery** capabilities

Regular reviews ensure the strategy evolves with organizational needs.

---

**Strategy Version**: 1.0  
**Owner**: DevOps Team  
**Review Date**: Quarterly  
**Last Updated**: December 2025
