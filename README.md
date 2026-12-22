<div align="right">
  🌍 <b>English</b> &nbsp;|&nbsp; <a href="README.ru.md"><b>Русский</b></a>
</div>

<div align="left">
  ⬅️ Back to <a href="https://github.com/devops-arcgeom/devops-portfolio#track-a"><b>DevOps Portfolio</b></a> &nbsp;·&nbsp; <b>Topic:</b> cloud &nbsp;·&nbsp; <a href="https://github.com/devops-arcgeom/aws-eks-platform"><b>aws-eks-platform</b></a> &nbsp;·&nbsp; <a href="https://github.com/devops-arcgeom/cloudflare-zero-trust-edge"><b>cloudflare-zero-trust-edge</b></a>
</div>

<div align="center">

# Layered Terraform AWS IaC

### Isolated State. Native S3 Locking. Zero Static Keys.

**Multi-environment Terraform blueprint for AWS VPC, EKS, Karpenter, and RDS.**

<br />

[![Terraform](https://img.shields.io/badge/PLANS-~70%25%20FASTER-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](#overview)
[![AWS](https://img.shields.io/badge/AWS-5%20STATE%20LAYERS-FF9900?style=for-the-badge&logo=amazonwebservices&logoColor=white)](#how-it-works)
[![Locking](https://img.shields.io/badge/DYNAMODB-0%20TABLES-10B981?style=for-the-badge)](#overview)
[![Auth](https://img.shields.io/badge/STATIC%20KEYS-0%20(100%25%20OIDC)-2563EB?style=for-the-badge&logo=githubactions&logoColor=white)](#security)

<p>
  <a href="#overview">💎 <b>Overview</b></a> &nbsp;·&nbsp;
  <a href="#features">✨ <b>Features</b></a> &nbsp;·&nbsp;
  <a href="#how-it-works">⚡ <b>How It Works</b></a> &nbsp;·&nbsp;
  <a href="#security">🛡️ <b>Security</b></a> &nbsp;·&nbsp;
  <a href="#deploy">🚀 <b>Quick Start</b></a> &nbsp;·&nbsp;
  <a href="#files">📚 <b>Files</b></a> &nbsp;·&nbsp;
  <a href="#faq">❓ <b>FAQ</b></a>
</p>

<p>
  <a href="#deploy"><img src="https://img.shields.io/badge/%F0%9F%9A%80%20QUICK%20START-0066FF?style=for-the-badge" alt="Quick Start" /></a>
  <a href=".github/workflows/terraform-drift.yml"><img src="https://img.shields.io/badge/DRIFT%20DETECTION%20CI-181717?style=for-the-badge&logo=githubactions&logoColor=white" alt="Drift Detection CI" /></a>
  <a href="https://github.com/devops-arcgeom/devops-portfolio#projects"><img src="https://img.shields.io/badge/%E2%AC%85%20ALL%20REPOS-10B981?style=for-the-badge" alt="All Repos" /></a>
</p>

</div>

---

<a id="overview"></a>
## 💎 Overview &amp; Measured Impact

Reusable modules stay cleanly separated from live AWS accounts (dev 111111111111 and prod 333333333333), with **5 independent state layers** per environment so every change remains fast, safe, and reviewable.

| Challenge | Before | **After (Measured Impact)** |
| :--- | :--- | :--- |
| **Slow, Risky Plans** | One monolithic state file | **5 isolated layers** — **~70% faster plans** &amp; contained blast radius |
| **Locking Overhead** | Separate DynamoDB lock table | **0 DynamoDB tables** — native S3 locking (Terraform 1.10+) |
| **CI Authentication** | Long-lived IAM access keys | **0 static AWS keys** — 100% short-lived GitHub OIDC roles |
| **Silent Drift** | Manual console changes go unnoticed | **Weekday 03:00 UTC checks** with leak-safe Slack/Telegram alerts |

> ☁️ Topic: **cloud** — pairs directly with **[aws-eks-platform →](https://github.com/devops-arcgeom/aws-eks-platform)**.

---

<a id="features"></a>
## ✨ Key Features

<table>
<tr>
<td valign="top" width="50%">

### 🏗️ Modular AWS Layers
* **3-tier VPC** with public, private, and isolated database subnets plus ALB/Karpenter discovery tags
* **Modern EKS** using API access entries, dedicated On-Demand system nodes, and Karpenter SQS/IAM
* **Private RDS PostgreSQL** with Secrets Manager auto-rotation and EKS-node-SG-only ingress

</td>
<td valign="top" width="50%">

### 🤖 Governance &amp; Automation
* **KMS-encrypted S3 state** with versioning, TLS-only policy, and accidental-delete protection
* **PR quality gate** running format, TFLint, Trivy (HIGH/CRITICAL), validate, and matrix plans
* **Declarative refactoring** via refactoring.tf (moved, import, removed) promoted through PRs

</td>
</tr>
</table>

---

<a id="how-it-works"></a>
## ⚡ How It Works

1. **Bootstrap once per account** — create the encrypted S3 state bucket and KMS key.
2. **Apply bottom-up** — Network → EKS → RDS → Kubernetes Addons.
3. **Review every PR** — automated lint, security scans, and read-only plans authenticate via OIDC.
4. **Detect drift daily** — weekday cron flags manual console changes without exposing raw plan output.

```mermaid
flowchart LR
    B["00-bootstrap\nS3 · KMS"] --> N["10-network\n3-Tier VPC"] --> E["20-eks\nEKS · System MNG"]
    N --> R["30-rds\nPrivate PG16"]
    E -->|node SG| R
    E -->|endpoint / OIDC| A["40-k8s-addons\nKarpenter · LBC · ESO"]
```

---

<a id="security"></a>
## 🛡️ Security &amp; Reliability

<table>
<tr>
<td valign="top" width="50%">

### 🔑 OIDC-Only CI/CD
Zero long-lived AWS keys in GitHub — workflows assume scoped short-lived IAM roles.

</td>
<td valign="top" width="50%">

### 🗄️ Isolated Database Tier
RDS has no internet route and accepts connections strictly from EKS worker security groups.

</td>
</tr>
<tr>
<td valign="top" width="50%">

### 🏷️ Safe Karpenter Placement
Controller runs on On-Demand system nodes; discovery tag applies only to the node SG.

</td>
<td valign="top" width="50%">

### 🚫 Leak-Safe Drift Alerts
Notifications send status, environment, layer, and run link — never raw plan output.

</td>
</tr>
</table>

---

<a id="deploy"></a>
## 🚀 Quick Start

| Order | Layer | Action |
| :-: | :--- | :--- |
| **0** | 00-bootstrap | Create KMS key &amp; S3 state bucket once per account |
| **1–3** | 10-network · 20-eks · 30-rds | Provision VPC, EKS + Karpenter IAM/SQS, and RDS |
| **4** | 40-k8s-addons | Install Karpenter Helm, AWS LBC, ESO &amp; Metrics Server |

<details>
<summary>📋 <b>View Format &amp; Deployment Commands</b></summary>

```console
terraform fmt -check -recursive .
terraform -chdir=environments/dev/00-bootstrap init
terraform -chdir=environments/dev/00-bootstrap apply
for layer in 10-network 20-eks 30-rds 40-k8s-addons; do
  terraform -chdir="environments/dev/${layer}" init
  terraform -chdir="environments/dev/${layer}" apply
done
```

</details>

---

<a id="files"></a>
## 🏗️ Tech Stack &amp; Key Files

<div align="center">
  <img src="https://skillicons.dev/icons?i=aws,terraform,githubactions,kubernetes" alt="AWS, Terraform, GitHub Actions, Kubernetes" />
</div>

<br />

| File | Purpose |
| :--- | :--- |
| **[modules/network/main.tf](modules/network/main.tf)** | 3-tier VPC with cost/HA NAT switching |
| **[modules/eks/main.tf](modules/eks/main.tf)** | EKS API mode, system MNG &amp; Karpenter prerequisites |
| **[modules/rds/main.tf](modules/rds/main.tf)** | Private encrypted RDS + Secrets Manager |
| **[modules/k8s-addons/main.tf](modules/k8s-addons/main.tf)** | Karpenter Helm &amp; EKS Blueprints addons |
| **[.github/workflows/terraform-pr.yml](.github/workflows/terraform-pr.yml)** | PR checks (fmt, TFLint, Trivy, OIDC plan) |
| **[.github/workflows/terraform-drift.yml](.github/workflows/terraform-drift.yml)** | Weekday drift check with safe alerts |

<details>
<summary>📂 <b>View Directory Tree</b></summary>

```text
terraform-aws-iac/
├── .github/workflows/  # terraform-pr.yml, terraform-drift.yml
├── modules/            # network, eks, rds, k8s-addons
├── environments/       # dev & prod (00-bootstrap .. 40-k8s-addons)
├── .gitignore
├── LICENSE
├── README.md
└── README.ru.md
```

</details>

---

<a id="faq"></a>
## ❓ Quick FAQ

<details>
<summary><b>Why no DynamoDB lock table?</b></summary>

Terraform 1.10+ provides native S3 locking via conditional writes, removing extra tables and IAM overhead.

</details>

<details>
<summary><b>Why separate 40-k8s-addons from 20-eks?</b></summary>

Avoids chicken-and-egg plan errors, decouples upgrade cycles, and ensures clean top-down destroy before VPC deletion.

</details>

---

<div align="center">

<p>
  <a href="https://github.com/devops-arcgeom/devops-portfolio#track-a">🏠 <b>Back to Portfolio</b></a> &nbsp;·&nbsp;
  <a href="https://github.com/devops-arcgeom/aws-eks-platform"><b>aws-eks-platform</b></a> &nbsp;·&nbsp;
  <a href="https://github.com/devops-arcgeom/cloudflare-zero-trust-edge"><b>cloudflare-zero-trust-edge</b></a> &nbsp;·&nbsp;
  <a href="#deploy">quick start</a> &nbsp;·&nbsp;
  <a href="#security">security</a> &nbsp;·&nbsp;
  <a href="#faq">faq</a>
</p>

<p><b>Part of the <a href="https://github.com/devops-arcgeom/devops-portfolio">DevOps Portfolio</a> — Topic: cloud.</b></p>

<p><sub>#Terraform &nbsp;·&nbsp; #AWS &nbsp;·&nbsp; #EKS &nbsp;·&nbsp; #IaC &nbsp;·&nbsp; #OIDC &nbsp;·&nbsp; #DriftDetection</sub></p>

</div>
