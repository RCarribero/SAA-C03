# AWS Solutions Architecture Portfolio (SAA-C03)

[![Terraform Offline Validation](https://github.com/<your-username>/SAA-C03/actions/workflows/terraform-validate.yml/badge.svg)](https://github.com/<your-username>/SAA-C03/actions/workflows/terraform-validate.yml)

A curated collection of production-minded **AWS reference architectures** implemented with **Terraform**, grounded in the **AWS Well-Architected Framework** and aligned with **AWS Certified Solutions Architect – Associate (SAA-C03)** design domains.

Each directory is a **self-contained, independently deployable architecture** featuring native AWS Terraform resources, FinOps cost controls (low-cost dev defaults with production HA feature toggles), security-by-default configurations, architectural trade-off analyses, and embedded diagrams.

---

## Architecture Catalog

| Architecture | SAA-C03 Domains | Core AWS Services | Key Pattern | Default Cost Profile |
| :--- | :--- | :--- | :--- | :--- |
| [alb-ec2-path-routing](./alb-ec2-path-routing/) | Design Secure Architectures, Design Resilient Architectures | VPC, ALB, EC2, IAM (SSM), Security Groups | Origin-locked EC2 behind multi-AZ ALB with fixed-response 404 & keyless SSM | ~\$18–35/mo (no NAT) |

---

## Engineering Principles

- **Self-Contained Projects**: Every architecture folder contains its own `terraform/`, documentation, diagrams, and optional application code (`src/`) with zero cross-project coupling.
- **Native Infrastructure as Code**: Built with native `aws_*` Terraform resources to keep networking, IAM boundaries, and security controls transparent and auditable.
- **FinOps by Default**: Right-sized / Free Tier defaults out of the box, paired with explicit boolean toggles (`enable_multi_az`, `single_nat_gateway`, etc.) to scale to production HA.
- **Security by Default**: Least-privilege IAM, IMDSv2 enforcement, SSM Session Manager instead of public SSH, S3 Block Public Access, and encryption in transit and at rest.
- **Offline CI Quality Gates**: Every push and pull request runs automated formatting, Terraform validation, linting, and static security scanning via GitHub Actions with zero live AWS spend.

---

## Repository Layout

```text
.
├── AGENTS.md                           # Engineering standards & agent workflow rules
├── README.md                           # Portfolio overview & architecture catalog
├── .github/workflows/
│   └── terraform-validate.yml          # Offline CI validation (fmt, validate, tflint, trivy)
└── <architecture-name>/
    ├── README.md                       # Business problem, Mermaid diagram, ADRs, FinOps & usage
    ├── terraform/                      # Self-contained Terraform configuration
    ├── docs/                           # Optional AWS-icon diagrams (PNG/Draw.io) & deep ADRs
    └── src/                            # Optional Lambda / script artifacts
```

---

## Disclaimer

All architectures are provided as reference implementations. Always review `terraform plan` and cost tables before deploying to an AWS account, and run `terraform destroy` immediately after testing to avoid unintended charges.
