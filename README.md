# VaultPay Cloud Infrastructure

Production-style AWS infrastructure for a FinTech transaction platform, built entirely with Terraform and split into reusable modules.

```mermaid
flowchart TB
    users["Internet users"] -->|"HTTP 80"| igw["Internet gateway"]

    subgraph vpc["VPC 10.0.0.0/20"]
        subgraph aza["Availability Zone us-east-1a"]
            subgraph pub_a["Public subnet"]
                alb_a["Load balancer"]
                nat["NAT gateway"]
            end
            subgraph app_a["App private subnet"]
                web_a["VaultPay app"]
            end
            subgraph db_a["DB private subnet"]
                rds_a[("PostgreSQL primary")]
            end
        end
        subgraph azb["Availability Zone us-east-1b"]
            subgraph pub_b["Public subnet"]
                alb_b["Load balancer"]
            end
            subgraph app_b["App private subnet"]
                web_b["VaultPay app"]
            end
            subgraph db_b["DB private subnet"]
                rds_b[("PostgreSQL standby, prod only")]
            end
        end
    end

    subgraph managed["Managed services used by the app tier"]
        ecr["ECR: container image"]
        sm["Secrets Manager: DB password"]
        s3["S3: alert reports"]
        iam["IAM role: instance identity"]
    end

    igw --> alb_a
    igw --> alb_b
    alb_a --> web_a
    alb_b --> web_b
    web_a -->|"5432"| rds_a
    web_b -->|"5432"| rds_a
    rds_a -.->|"replication"| rds_b
    web_a -.->|"outbound only"| nat
    web_b -.->|"outbound only"| nat
    managed -.-> web_a
    managed -.-> web_b
```

## Overview

VaultPay is a FinTech platform that processes financial transactions for businesses, so the infrastructure is built around two priorities: staying available, and keeping customer financial data locked down. This repository holds the complete AWS environment, defined as code so it can be stood up or torn down on demand.

## How it works

A customer request comes in through an Application Load Balancer in the public subnets, which spreads it across two application servers running the VaultPay app in Docker containers. Those servers sit in private subnets with no direct access from the internet, and they read and write to a managed PostgreSQL database in separate, isolated private subnets. The whole environment runs across two Availability Zones for redundancy.

## Key design decisions

- **The database trusts an identity, not an address range.** The database security group accepts port 5432 only from the application security group. Anything else placed in the same subnets gets no database access.
- **Only the load balancer is public.** The app servers and the database have no public addresses, and the database subnets have no route out to the internet at all. Traffic follows a fixed chain: internet to load balancer, load balancer to app, app to database.
- **No secrets in the code.** The database password is created and held by AWS Secrets Manager (`manage_master_user_password`), and the app fetches it at runtime through its IAM role.
- **Least-privilege IAM.** The instance role can read one specific secret and write only to the `reports/` prefix of one specific S3 bucket.
- **No SSH.** Servers are reached through AWS Systems Manager Session Manager, so there are no key pairs to manage and port 22 is never open. Every session is logged in CloudTrail.
- **Encrypted at rest.** The RDS storage is encrypted, and the S3 bucket blocks all public access.
- **Self-healing.** An Auto Scaling Group keeps two healthy instances across two Availability Zones, judged by the load balancer's health check, and replaces any that fail.
- **Remote state with locking.** Terraform state lives in S3 with native lock files, so two runs can't write at once.

## Security group chain

| Group | Allows in | From |
| --- | --- | --- |
| ALB | TCP 80 | The internet |
| Application | TCP 80 | The ALB security group only |
| Database | TCP 5432 | The application security group only |

## Environments

Per-environment values live in `env_vars/`. Both use the same code.

| Setting | dev | prod |
| --- | --- | --- |
| Multi-AZ database | No | Yes |
| Backup retention | 1 day | 7 days |
| Deletion protection | Off | On |
| Final snapshot on destroy | Skipped | Taken |
| ECR and S3 force-delete on destroy | On | Off |

## Built with

- **AWS:** VPC, EC2 Auto Scaling, Application Load Balancer, RDS (PostgreSQL), Secrets Manager, ECR, IAM, Systems Manager (Session Manager), S3
- **Terraform** (AWS provider 6.x) for all infrastructure
- **Docker** for the application image

## Project structure

```text
.
├── main.tf                     # provider and the three module calls
├── app.tf                      # shared app security group and the ALB-to-app rule
├── variables.tf
├── outputs.tf                  # re-exports module outputs
├── backend.tf                  # remote state in S3
├── terraform.tfvars            # shared config values, no secrets
├── env_vars/
│   ├── dev.tfvars
│   └── prod.tfvars
└── modules/
    ├── vpc/                    # network: subnets, routing, gateways
    ├── database/               # RDS instance, subnet group, database security group
    └── application/            # ALB, launch template, auto scaling group,
                                # ECR, IAM role, S3 runtime bucket, user_data.sh
```

The application security group lives at the root on purpose. Both the database module and the application module need its ID, so keeping it above them avoids a circular module dependency. The rule that lets the ALB reach it is a standalone `aws_vpc_security_group_ingress_rule` for the same reason.

## Deploy it

Prerequisites: an AWS account, the AWS CLI configured, Terraform and Docker installed, and an S3 bucket for Terraform state with its name set in `backend.tf`.

The servers pull their image from ECR when they first boot, so the repository has to hold the image before the full apply:

```bash
terraform init

# 1. Create only the container registry
terraform apply -var-file=env_vars/dev.tfvars -target=module.application.aws_ecr_repository.main

# 2. Push the application image (replace <account-id>)
docker pull cloudportfoliosystem/vaultpay:latest
docker tag cloudportfoliosystem/vaultpay:latest <account-id>.dkr.ecr.us-east-1.amazonaws.com/vaultpay:latest
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-east-1.amazonaws.com
docker push <account-id>.dkr.ecr.us-east-1.amazonaws.com/vaultpay:latest

# 3. Build everything else
terraform apply -var-file=env_vars/dev.tfvars

# 4. Open the site (use http://, the load balancer does not serve HTTPS yet)
terraform output alb_dns_name
```

The database takes 10 to 15 minutes to create, and the servers need a few more minutes to pass their health checks.

To read a server's container logs without SSH, open the instance in the EC2 console, choose Connect, then the Session Manager tab, and run `sudo docker logs vaultpay`.

The stack bills while it runs, so tear it down when you are finished:

```bash
terraform destroy -var-file=env_vars/dev.tfvars
```

## What I verified

- The dashboard loads through the load balancer and reads from the database.
- Submitting an alert writes a JSON file under `reports/` in the S3 bucket, which exercises the instance role's permissions.
- Terminating an instance on purpose triggers a replacement, and traffic recovers once the new one passes its health check.
- A Session Manager session reaches a private instance with no SSH key and no open port.

## What I would build next

- HTTPS on the load balancer with an ACM certificate
- `moved` blocks for refactors instead of destroy and rebuild, so a running stack is never touched
- Separate state per environment
- One NAT gateway per Availability Zone, so an AZ failure doesn't cut off outbound access for the other zone (this build uses a single NAT to keep dev costs down)
- A CI/CD pipeline that runs `terraform plan` on pull requests
- Centralized logging and monitoring

---

Built by Reye Taylor as a portfolio project.
