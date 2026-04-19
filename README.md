# 🚀 AWS 3-Tier Architecture with Terraform (Dev Environment)

This project provisions a complete **3-tier AWS infrastructure** using Terraform.

---

## 📌 Architecture

### Network
- VPC: `10.0.0.0/16`
- 2 Public Subnets (ALB + Bastion)
- 2 Frontend Private Subnets
- 2 Backend Private Subnets
- 2 RDS Private Subnets
- NAT Gateway (single AZ)

---

## 🖥️ Compute Layer

- 2 × Bastion Hosts (public)
- 2 × Frontend Servers (private)
- 1 × Backend Server (private)

---

## ⚖️ Load Balancer

- Application Load Balancer (ALB)
- Target Group → Frontend instances
- HTTP listener (port 80)

---

## 🗄️ Database

- Amazon RDS MySQL
- db.t3.micro
- Private subnets only
- Accessible only from backend layer

---

## 🔐 Security Groups

| Component | Access |
|----------|--------|
| Bastion | SSH (22) from internet |
| ALB | HTTP/HTTPS (80/443) |
| Frontend | HTTP from ALB + SSH from Bastion |
| Backend | SSH from Bastion + port 5000 from Frontend |
| RDS | MySQL 3306 from Backend |

---

## 🔑 SSH Key

Terraform automatically generates:

- `dev-key.pem`

> Use this file in MobaXterm or SSH client.

### Fix permissions:
```bash
chmod 400 dev-key.pem