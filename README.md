# Infrastructure as Code (IaC): Automated AWS VPC & Web Server with Terraform

An automated, repeatable cloud infrastructure deployment built with **Terraform** on AWS (`ap-southeast-1`). With a single `terraform apply`, this configuration provisions an isolated custom Virtual Private Cloud (VPC), public networking components, a least-privilege Security Group, and an Amazon Linux 2023 EC2 web server bootstrapped with Nginx—and tears down every resource cleanly via `terraform destroy` to maintain a **$0.00** footprint.

---

## Architecture

```text
[Terraform CLI: terraform apply]
               │
               ▼
┌──────────────────────────────────────────────┐
│  Custom VPC (10.0.0.0/16) — ap-southeast-1   │
│  ├── Internet Gateway (IGW)                  │
│  ├── Public Route Table (0.0.0.0/0 -> IGW)   │
│  └── Public Subnet (10.0.1.0/24)             │
│        └── Security Group (HTTP 80 Only)     │
│              └── EC2 Instance (t3.micro)     │
│                    └── Nginx Web Server      │
└──────────────────────────────────────────────┘
