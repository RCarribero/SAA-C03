# AGENTS.md — AWS Solutions Architecture Portfolio (SAA-C03)

This document defines the engineering standards, repository structure, Terraform conventions, FinOps/security guardrails, documentation rules, and mandatory agent workflow for this repository.

## 1. Purpose & Portfolio Positioning

- This repository is a **production-minded AWS Solutions Architecture portfolio** designed for technical recruiters, hiring managers, LinkedIn showcases, and CV references, aligned with **AWS Certified Solutions Architect – Associate (SAA-C03)** domains.
- **Professional framing only**: Every project must be presented as a realistic business and engineering solution (architecture reference), never as "course homework", "lab exercises", or "practice drills".
- **Language**: All repository content MUST be written in **English** — including folder names, Terraform resources, variable descriptions, code comments, Mermaid diagrams, `README.md` files, and Git commit messages.

---

## 2. Repository Structure

Each architecture lives directly under the repository root as a **100% self-contained directory**:

```text
SAA-C03/
├── AGENTS.md                           # Agent operating rules & engineering standards
├── README.md                           # Portfolio overview & auto-maintained architecture catalog
├── .gitignore                          # Terraform, AWS credentials, and OS/IDE exclusions
├── .github/
│   └── workflows/
│       └── terraform-validate.yml      # Offline CI quality gates (zero AWS credentials)
└── <architecture-name>/                # Self-contained architecture (kebab-case, no numbers)
    ├── README.md                       # Solutions Architect documentation + Mermaid diagram
    ├── terraform/                      # All Infrastructure as Code for this architecture
    │   ├── versions.tf                 # Terraform & provider version constraints
    │   ├── providers.tf                # AWS provider configuration + default_tags
    │   ├── backend.tf.example          # Optional remote S3 backend template (use_lockfile = true)
    │   ├── variables.tf                # Typed, validated inputs (including FinOps/HA toggles)
    │   ├── locals.tf                   # Naming conventions and derived values
    │   ├── outputs.tf                  # Useful, documented outputs
    │   ├── terraform.tfvars.example    # Safe example variable overrides
    │   ├── network.tf                  # Domain-split files as needed (network, iam, security,
    │   ├── security.tf                 #   compute, database, storage, observability, etc.)
    │   └── modules/                    # Optional local child modules (only when complexity justifies it)
    │       └── <component>/
    ├── docs/                           # Optional: architecture.png / .drawio for LinkedIn, deep ADRs
    └── src/                            # Optional: Lambda code, user-data scripts, or helper artifacts
```

### Naming Conventions

- **Project directories**: Use descriptive, use-case-oriented `kebab-case` **without numeric prefixes**.
  - Good: `ha-multi-az-web-tier`, `serverless-event-driven-orders`, `hub-spoke-transit-gateway`, `zero-trust-private-api`
  - Avoid: `01-ec2-lab`, `exercise-2`, `s3-practice`, `homework-vpc`
- **Terraform resource identifiers**: Use `snake_case`, descriptive and concise (e.g., `aws_lb.application`, `aws_subnet.private_app`).
- **AWS resource `Name` tags / names**: Derive consistently from `locals.tf` using `${local.name_prefix}-<component>` (where `local.name_prefix = "${var.project_name}-${var.environment}"`).

---

## 3. Mandatory Agent Workflow ("Design First, Code Second")

When the user asks to create a new architecture or perform a major refactor, follow this four-stage workflow strictly:

### Stage 1 — Architectural Proposal (Wait for Approval)
Before creating project files, present a concise **Architectural Brief** containing:
1. Proposed directory name (`kebab-case`, no numeric prefix).
2. Business scenario & technical problem statement.
3. Core AWS services and high-level traffic/data flow.
4. Planned file layout (including whether local `terraform/modules/` or `src/` are warranted).
5. FinOps strategy (default low-cost configuration vs. production HA toggles).
6. Key architectural trade-offs (e.g., ALB vs. NLB, SQS vs. EventBridge, RDS vs. DynamoDB).

**Stop and wait for explicit user approval** before generating code (unless the user explicitly tells you to skip the proposal and implement directly).

### Stage 2 — Implementation
Once approved:
1. Create the self-contained `<architecture-name>/` directory following Section 2.
2. Write clean, idiomatic Terraform following Sections 4, 5, and 6.
3. Write the Solutions Architect `README.md` with an embedded Mermaid diagram following Section 7.

### Stage 3 — Offline Verification (Zero AWS Execution)
Run all available **offline** validation checks inside `<architecture-name>/terraform/`:
1. `terraform fmt -check -recursive` (or run `terraform fmt -recursive` and confirm clean diff).
2. `terraform init -backend=false`
3. `terraform validate`
4. If installed locally, run static analysis (`tflint`, `trivy config .`, or `checkov -d .`) and address genuine security/linting issues.

Fix all errors before reporting completion. Never fabricate or assume validation output.

### Stage 4 — Root Catalog Sync
Update the **Architecture Catalog** table in the root `README.md` with the new architecture's link, SAA-C03 domain(s), core AWS services, key pattern, and default cost profile.

---

## 4. Terraform Engineering Standards

### Modularization & Independence
- **Self-contained projects**: Never create cross-project dependencies or a shared root `/modules/` directory. Every `<architecture-name>/` folder must be independently readable, validatable, and deployable.
- **Native `aws_*` resources first**: Prefer writing native Terraform AWS provider resources over black-box community Registry modules (`terraform-aws-modules/*`) so every VPC route, IAM policy, and security group demonstrates hands-on AWS architectural mastery.
- **Pragmatic local modules**: Split configuration into domain-focused `.tf` files (`network.tf`, `security.tf`, `iam.tf`, `compute.tf`, `database.tf`, `storage.tf`, `observability.tf`) by default. Introduce local child modules under `terraform/modules/<component>/` **only** in medium-to-large architectures where encapsulation or repetition genuinely improves readability.

### Code Quality & Idioms
- **Version pinning**: Always include `versions.tf` pinning `required_version` (e.g., `>= 1.10.0`) and `hashicorp/aws` (e.g., `~> 5.0`).
- **Default tags**: Configure `default_tags` in `providers.tf` with at least:
  - `Project = var.project_name`
  - `Environment = var.environment`
  - `ManagedBy = "Terraform"`
  - `Repository = "SAA-C03"`
- **Dynamic data sources**: Never hardcode Account IDs, region names in ARNs, availability zone lists, or AMI IDs. Use `aws_caller_identity`, `aws_region`, `aws_availability_zones`, `aws_ssm_parameter` (recommended for Amazon Linux 2023 AMIs), or `aws_ami`.
- **Variables**: Every variable MUST define `type` and `description`. Add `validation` blocks for critical inputs (CIDRs, environments, instance types, feature flags). Mark secrets or sensitive values with `sensitive = true`.
- **Outputs**: Every output MUST include a clear `description` and expose actionable endpoints/identifiers (ALB DNS, API URL, SSM command hints, bucket names).
- **State management**:
  - Keep local state as the default (gitignored) so anyone can run `terraform init -backend=false` and `terraform validate` cleanly without pre-provisioned AWS state infrastructure.
  - Include a commented `backend.tf.example` showing production remote state on S3 with native S3 locking (`use_lockfile = true`, `encrypt = true`).
- **Example variables**: Provide `terraform.tfvars.example` with safe, non-sensitive defaults; never commit `terraform.tfvars` or `*.tfstate`.

---

## 5. FinOps & Cost-Conscious Design Rules

SAA-C03 architectures frequently involve billable managed services (NAT Gateways, ALB, RDS Multi-AZ, Transit Gateway, OpenSearch, etc.). All Terraform code must reflect **cost-conscious engineering**:

1. **Low-cost / Free Tier defaults**:
   - Use minimal right-sized defaults (`t3.micro`/`t4g.micro`, `db.t4g.micro`, on-demand/pay-per-request DynamoDB, short CloudWatch log retention such as `7` or `14` days).
   - Prefer serverless or VPC Gateway Endpoints (S3, DynamoDB — free) over NAT Gateways or Interface Endpoints when architecturally appropriate.
2. **Production HA feature toggles**:
   - Expose clear boolean variables to scale from cost-optimized dev/demo mode to production HA mode, such as:
     - `enable_multi_az` (default `false` for costly stateful tiers like RDS, or clearly documented)
     - `enable_nat_gateway` / `single_nat_gateway` (default `single_nat_gateway = true` or `enable_nat_gateway = false` when optional)
     - `enable_deletion_protection` (default `false` so ephemeral demos destroy cleanly)
     - `enable_kms_cmk` (default `false`, using SSE-S3/AWS-managed keys by default to avoid per-key monthly charges unless KMS CMK is central to the architecture)
3. **Explicit cost visibility**:
   - Every `README.md` MUST include a transparent **Estimated Monthly Cost** table comparing Default (Dev/Demo) vs. Production HA mode, calling out hourly/fixed cost drivers (e.g., NAT Gateway, ALB, RDS) and reminding the reader to run `terraform destroy`.

---

## 6. Security & AWS Well-Architected Baseline

Every architecture must follow security-by-default practices:

- **Least-privilege IAM**: Define policies via `data "aws_iam_policy_document"` with explicit actions and scoped resource ARNs. Avoid wildcard `*` actions or resources unless strictly required by AWS (and document why if used).
- **No public SSH / Bastion sprawl**: Never open port `22` to `0.0.0.0/0`. Use **AWS Systems Manager (SSM) Session Manager** (via IAM instance profile) or EC2 Instance Connect Endpoint for private instance administration.
- **IMDSv2 enforced**: All EC2 instances and Launch Templates MUST enforce IMDSv2 (`metadata_options { http_tokens = "required" }`).
- **Encryption everywhere**:
  - Enable encryption at rest on S3, EBS, RDS, DynamoDB, SQS, SNS, and EFS.
  - Enforce encryption in transit (HTTPS/TLS, S3 bucket policy denying `aws:SecureTransport = false` where applicable).
- **S3 protection**: Always attach `aws_s3_bucket_public_access_block` with all four flags set to `true` on private buckets (for static website hosting, serve via CloudFront + Origin Access Control (OAC), never public S3 buckets).
- **Network segmentation**: Place compute and database tiers in private/isolated subnets whenever applicable. Chain Security Groups by referencing source Security Group IDs rather than broad CIDR ranges.
- **Zero hardcoded secrets**: Never commit AWS keys, passwords, tokens, private keys, personal emails, or real AWS Account IDs. Use AWS Secrets Manager, SSM Parameter Store, or `random_password` + Secrets Manager for demo credentials.

---

## 7. Documentation & Diagram Standards

Every `<architecture-name>/README.md` must be concise, human-sounding, and scannable in **under 2 minutes**.

### Writing Style & Anti-Fluff Guardrails
- **Pragmatic engineer-to-engineer voice**: Write direct sentences backed by concrete facts, zero padding, and zero filler.
- **Ban corporate buzzwords and AI clichés**: Never use terms like *"robust"*, *"seamless"*, *"leverage"*, *"cutting-edge"*, *"empower"*, *"delve into"*, *"comprehensive solution"*, or similar fluff.
- **Zero redundancy**: Never repeat the same facts across the summary, diagram, and trade-offs. Omit the folder tree section whenever the project follows the standard layout in Section 2.

### Required `README.md` Template (Strict Caps)

1. **Title & Summary**: Clear architecture title + **max 2–3 direct sentences** stating what the architecture does and the problem it solves.
2. **Architecture Diagram**:
   - An inline **Mermaid** diagram (`flowchart` / `graph`) kept strictly synchronized with the Terraform code.
   - If `docs/architecture.png` exists (e.g., an AWS-icon diagram for LinkedIn), embed it (`![Architecture Diagram](./docs/architecture.png)`) in place of or alongside the Mermaid diagram.
3. **Key Trade-offs (ADRs)**: **Max 3–5 concise bullet points** formatted as *"X over Y because of Z"*. Fold any relevant AWS Well-Architected rationale (security, reliability, cost, performance) directly into these bullets — do **not** add a separate repetitive Well-Architected section.
4. **Estimated Monthly Cost**: Compact 2-column comparison table (**Default** vs. **Prod HA**) calling out primary cost drivers, followed by a **1-line reminder** to run `terraform destroy`.
5. **Quickstart & Cleanup**: Exact CLI commands only (`init`, `plan`, `apply`, `destroy`) — no verbose explanations of what standard Terraform commands do.
6. **Key Inputs & Outputs**: Short tables covering only high-signal variables (FinOps/HA toggles, sizing switches) and actionable outputs. Skip obvious boilerplate variables such as `region` or `project_name`.
7. **Verification**: **2–3 concrete commands or checks** (e.g., `curl` endpoint, SSM Session Manager check, CloudWatch log query) to verify a deployed stack works.

---

## 8. Hard Guardrails — What Agents MUST NEVER Do

1. **NEVER execute live AWS operations or incur real cloud costs**:
   - Do **NOT** run `terraform apply`, `terraform destroy`, or `terraform plan` against a live AWS account.
   - Do **NOT** run mutating or billable `aws` CLI / SDK commands.
   - All agent validation must remain 100% **offline/static** (`terraform fmt`, `terraform init -backend=false`, `terraform validate`, `tflint`, `trivy`, `checkov`).
2. **NEVER commit secrets or Terraform runtime artifacts**:
   - Never stage or commit `*.tfstate`, `*.tfstate.*`, `.terraform/`, `*.tfvars` (only `*.tfvars.example`), `.env`, PEM keys, or AWS credentials.
3. **NEVER frame projects as homework**:
   - Do not use phrases like "SAA-C03 Exercise 1", "Lab assignment", "Homework", or "Practice task" in folder names, titles, or README narratives.
4. **NEVER break project independence**:
   - Do not introduce shared root modules or relative imports (`../../...`) across sibling project folders.
5. **NEVER skip validation or fabricate results**:
   - Do not claim `terraform validate` or linters passed unless you actually ran them and observed zero errors. If a tool is not installed locally, state that explicitly.
6. **NEVER deploy insecure shortcuts**:
   - No `0.0.0.0/0` SSH/RDP, no `AdministratorAccess` or `*:*` IAM policies, no unencrypted storage, no IMDSv1, no hardcoded credentials.
