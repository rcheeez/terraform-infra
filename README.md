# AWS Terraform Infrastructure

A production-ready, modular Terraform infrastructure for deploying a secure 3-tier web application on AWS with bastion host access.

![Infrastructure Diagram](generated-diagrams/infrastructure-diagram.png)

## Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Infrastructure Components](#infrastructure-components)
- [Security Features](#security-features)
- [Cost Optimization](#cost-optimization)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Configuration](#configuration)
- [Deployment](#deployment)
- [Accessing Resources](#accessing-resources)
- [Modules](#modules)
- [Troubleshooting](#troubleshooting)
- [Cleanup](#cleanup)

## Overview

This Terraform project creates a secure, scalable AWS infrastructure with:

- **3-Tier Architecture**: Web, Application, and Database layers
- **Application Load Balancer**: High availability and traffic distribution
- **Bastion Host Access**: Secure SSH access to private resources
- **Cost Optimized**: Single NAT Gateway for development environments
- **Security First**: Proper security groups and IAM roles
- **Modular Design**: Reusable Terraform modules

## Architecture

### Network Design
```
Internet → IGW → Public Subnet → ALB → Bastion Host
                      ↓              ↓
                 NAT Gateway    Load Balancer
                      ↓              ↓
              Private Subnet → App Servers → RDS Database
```

### Infrastructure Flow
1. **External Access**: Users connect via internet to Application Load Balancer
2. **Load Balancer**: Distributes traffic across application servers
3. **Bastion Host**: Secure jump server in public subnet for SSH access
4. **Application Servers**: Private EC2 instances running applications
5. **Database**: RDS MySQL in private subnet
6. **Storage**: S3 bucket for application data
7. **Security**: IAM roles and security groups for access control

## Infrastructure Components

| Component | Purpose | Location |
|-----------|---------|----------|
| **VPC** | Network isolation | `10.0.0.0/16` |
| **Public Subnets** | Internet-facing resources | `10.0.1.0/24`, `10.0.3.0/24` |
| **Private Subnets** | Application and database | `10.0.2.0/24`, `10.0.4.0/24` |
| **Application Load Balancer** | Traffic distribution | Public subnet |
| **Bastion Host** | SSH access point | Public subnet |
| **App Servers** | Application instances | Private subnet |
| **RDS MySQL** | Database | Private subnet |
| **S3 Bucket** | Object storage | Global |
| **NAT Gateway** | Outbound internet for private resources | Public subnet |

## Security Features

### Network Security
- **Security Groups**: Restrictive ingress/egress rules
- **Private Subnets**: Application and database isolation
- **Bastion Host**: Single point of SSH access
- **NACLs**: Additional network-level security

### Access Control
- **IAM Roles**: Least privilege access for EC2 instances
- **SSH Key Pairs**: Secure authentication
- **Secrets Manager**: Encrypted database credentials
- **S3 Encryption**: Server-side encryption enabled

### Security Group Rules

| Security Group | Port | Protocol | Source | Purpose |
|----------------|------|----------|--------|---------|
| **ALB SG** | 80 | TCP | 0.0.0.0/0 | HTTP traffic |
| **Bastion SG** | 22 | TCP | Your IP | SSH access |
| **App SG** | 22 | TCP | Bastion SG | SSH from bastion |
| **App SG** | 3000 | TCP | ALB SG | Application traffic |
| **RDS SG** | 3306 | TCP | App SG | Database access |

## Cost Optimization

### Development Environment
- **Single NAT Gateway**: Saves ~$32/month vs. multi-AZ setup
- **t3.micro Instances**: Cost-effective for development
- **On-Demand Pricing**: No long-term commitments

### Production Considerations
- **Multi-AZ NAT**: High availability (automatic for prod environment)
- **Reserved Instances**: Cost savings for production workloads
- **Auto Scaling**: Dynamic resource allocation

## Prerequisites

### Required Tools
- [Terraform](https://terraform.io/downloads) >= 1.5.0
- [AWS CLI](https://aws.amazon.com/cli/) configured
- SSH key pair for EC2 access

### AWS Permissions
Your AWS credentials need permissions for:
- EC2, VPC, RDS, S3, IAM, Secrets Manager
- Or use `AdministratorAccess` policy for simplicity

### Backend Setup
This project uses a remote Terraform backend that has already been created and configured. The backend consists of:

- **S3 Bucket**: `terraform-state-bucket-11012026` for state storage
- **DynamoDB Table**: `terraform-locks` for state locking
- **Encryption**: AES256 server-side encryption enabled
- **Versioning**: S3 bucket versioning enabled for state history

The backend configuration is already set up in the environment files and ready to use.

## Quick Start

### 1. Clone and Configure
```bash
git clone <repository-url>
cd aws_terraform/envs/dev
```

### 2. Generate SSH Key
```bash
ssh-keygen -t rsa -b 4096 -f ~/.ssh/aws-key
cat ~/.ssh/aws-key.pub  # Copy this key
```

### 3. Update Configuration
Edit `terraform.tfvars`:
```hcl
# Replace with your actual public key
public_key = "ssh-rsa AAAAB3NzaC1yc2E... your-actual-key"

# Optional: Restrict to your IP for better security
allowed_ssh_cidr = "YOUR_IP/32"
```

### 4. Deploy
```bash
terraform init
terraform plan
terraform apply
```

## Configuration

### Environment Variables
| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `environment` | Environment name | - | ✅ |
| `aws_region` | AWS region | - | ✅ |
| `vpc_cidr_block` | VPC CIDR | - | ✅ |
| `public_key` | SSH public key | - | ✅ |
| `ami_id` | EC2 AMI ID | - | ✅ |
| `instance_type` | EC2 instance type | - | ✅ |
| `instance_count` | Number of app servers | 1 | ❌ |
| `allowed_ssh_cidr` | SSH access CIDR | 0.0.0.0/0 | ❌ |

### Customization
- **Instance Count**: Modify `instance_count` for multiple app servers
- **Instance Types**: Change `instance_type` for different performance
- **Database**: Modify RDS settings in variables
- **Networking**: Adjust CIDR blocks for different network design

## Deployment

### Initialize Terraform
```bash
cd envs/dev
terraform init
```

### Plan Deployment
```bash
terraform plan
```

### Apply Changes
```bash
terraform apply
```

### Verify Deployment
```bash
# Check outputs
terraform output

# Test bastion access
ssh -i ~/.ssh/aws-key ec2-user@$(terraform output -raw bastion_public_ip)
```

## Accessing Resources

### SSH to Bastion Host
```bash
ssh -i ~/.ssh/aws-key ec2-user@<bastion-public-ip>
```

### SSH to Application Servers
```bash
# Method 1: Through bastion (two-step)
ssh -i ~/.ssh/aws-key ec2-user@<bastion-public-ip>
ssh ec2-user@<app-private-ip>

# Method 2: Direct jump (one command)
ssh -i ~/.ssh/aws-key -J ec2-user@<bastion-public-ip> ec2-user@<app-private-ip>
```

### Database Access
```bash
# From app server
mysql -h <rds-endpoint> -u dev_admin -p
```

### Application Access
```bash
# Via Load Balancer (public access)
curl http://<alb-dns-name>

# Port forward through bastion
ssh -L 3000:<app-private-ip>:3000 ec2-user@<bastion-public-ip>
# Then access: http://localhost:3000
```

## Modules

### Module Structure
```
modules/
├── vpc/          # VPC, subnets, routing
├── security/     # Security groups
├── alb/          # Application Load Balancer
├── bastion/      # Bastion host and key pair
├── ec2/          # Application servers
├── rds/          # Database and secrets
├── s3/           # Object storage
└── iam/          # IAM roles and policies
```

### Module Dependencies
```
VPC → Security Groups → ALB/Bastion/IAM/S3 → RDS/EC2
```

### Key Features
- **Modular Design**: Reusable across environments
- **Implicit Dependencies**: Automatic resource ordering
- **Cost Optimization**: Environment-aware NAT Gateway deployment
- **Security**: Least privilege access patterns

## Troubleshooting

### Common Issues

#### 1. Invalid Public Key
**Error**: `InvalidKeyPair.Format`
**Solution**: Ensure public key is in correct format:
```bash
ssh-keygen -t rsa -b 4096 -f ~/.ssh/aws-key
cat ~/.ssh/aws-key.pub  # Use this exact output
```

#### 2. Backend State Issues
**Error**: `Backend configuration changed`
**Solution**: Reinitialize backend:
```bash
terraform init -reconfigure
```

#### 3. Resource Already Exists
**Error**: `AlreadyExistsException`
**Solution**: Import existing resource or use different names:
```bash
terraform import aws_s3_bucket.main bucket-name
```

#### 4. Permission Denied
**Error**: `UnauthorizedOperation`
**Solution**: Check AWS credentials and permissions:
```bash
aws sts get-caller-identity
aws iam get-user
```

### Debugging Commands
```bash
# Check Terraform state
terraform state list

# Show resource details
terraform state show aws_instance.app

# Refresh state
terraform refresh

# Enable debug logging
export TF_LOG=DEBUG
terraform apply
```

## Cleanup

### Destroy Infrastructure
```bash
# Destroy all resources
terraform destroy

# Destroy specific resource
terraform destroy -target=module.ec2
```

### Manual Cleanup (if needed)
```bash
# Empty S3 bucket if destroy fails
aws s3 rm s3://bucket-name --recursive

# Delete stuck secrets
aws secretsmanager delete-secret --secret-id secret-name --force-delete-without-recovery
```

### Cost Verification
```bash
# Check for remaining resources
aws ec2 describe-instances --query 'Reservations[*].Instances[?State.Name!=`terminated`]'
aws rds describe-db-instances
aws s3 ls
```

---

## Support

For issues and questions:
1. Check [Troubleshooting](#troubleshooting) section
2. Review Terraform logs with `TF_LOG=DEBUG`
3. Verify AWS permissions and quotas
4. Check AWS service status

## License

This project is licensed under the MIT License - see the LICENSE file for details.
