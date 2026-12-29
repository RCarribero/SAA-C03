# ALB-Protected Multi-AZ EC2 with Path-Based 404 Routing

Exposes two keyless EC2 web servers behind an internet-facing Application Load Balancer (ALB) spanning every Availability Zone in the target European AWS region (`eu-west-1` by default). Direct inbound access to the instances is blocked at the Security Group layer so HTTP traffic enters exclusively through the ALB, while `/error` and `/error/*` return a custom HTTP 404 directly from the load balancer.

## Architecture Diagram

```mermaid
flowchart LR
    Client["Internet Client"] -->|HTTP :80| ALB["ALB (All Region AZs)\nSG: alb-sg (0.0.0.0/0 :80)"]

    subgraph VPC["VPC (10.0.0.0/16) — eu-* Region"]
        ALB -->|"/error, /error/*"| R404["Fixed Response\nHTTP 404 Custom HTML"]
        ALB -->|"Default Forward\nHTTP :80 (ec2-sg allows only alb-sg)"| TG["Target Group\nHealth Check: /"]

        subgraph Subnets["Public Subnets (1 per AZ)"]
            EC2A["EC2 Web 1 (No Key Pair)\nIMDSv2 + Encrypted EBS\nhttpd: Private & Public IP"]
            EC2B["EC2 Web 2 (No Key Pair)\nIMDSv2 + Encrypted EBS\nhttpd: Private & Public IP"]
        end

        TG --> EC2A
        TG --> EC2B
    end

    Admin["Operator"] -.->|"SSM Session Manager\n(IAM Instance Profile, no :22)"| EC2A
    Admin -.->|"SSM Session Manager\n(IAM Instance Profile, no :22)"| EC2B
```

## Key Trade-offs (ADRs)

- **SSM Session Manager over SSH port 22 with key pairs** because keyless IAM-backed sessions eliminate bastion hosts, static SSH credentials, and public ingress on port 22.
- **ALB Security Group reference (`referenced_security_group_id`) over CIDR allowlists** because EC2 instances stay unreachable from the internet on port 80 even though they carry public IPv4 addresses.
- **Public subnets without NAT Gateway over private subnets + NAT Gateway** because default demo instances need outbound access for `dnf install httpd` and must report a public IP via IMDSv2 without incurring ~\$32–36/month for a NAT Gateway. For production, move compute to private subnets behind a NAT Gateway or VPC Endpoints.
- **ALB `fixed-response` rule for `/error` over backend 404 handling** because invalid error paths terminate at the load balancer without consuming EC2 connections or CPU.
- **Single European region (all AZs dynamically discovered) over multi-region** because an AWS ALB is regional and automatically attaches to every AZ in that region; active-active multi-region requires Route 53 or Global Accelerator.

## Estimated Monthly Cost

| Mode | Configuration | Est. Monthly Cost (`eu-west-1`) | Primary Cost Drivers |
| :--- | :--- | :--- | :--- |
| **Default (Dev/Demo)** | 2x `t3.micro`, 1 ALB, 0 NAT Gateways, 2x 8 GB gp3 EBS | ~\$18–35/mo *(lower on Free Tier)* | ALB fixed hourly charge (~\$16–18/mo + LCU); `t3.micro` compute (~\$15/mo outside Free Tier) |
| **Prod HA** | 2+ instances in private subnets, 1–3 NAT Gateways, HTTPS (ACM), deletion protection | ~\$55–130+/mo | NAT Gateway(s) (~\$32–36/mo each + data processing), ALB, EC2 sizing |

> Run `terraform destroy` immediately after testing to avoid ongoing ALB and EC2 charges.

## Quickstart & Cleanup

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

Cleanup:

```bash
terraform destroy
```

## Key Inputs & Outputs

| Variable | Default | Description |
| :--- | :--- | :--- |
| `aws_region` | `"eu-west-1"` | Target European region (`eu-*`); ALB spans all its available AZs. |
| `instance_type` | `"t3.micro"` | EC2 instance type for backend servers. |
| `instance_count` | `2` | Number of keyless EC2 instances (2–6). |
| `enable_deletion_protection` | `false` | Protects the ALB from accidental deletion. |
| `custom_404_html` | Built-in HTML | Body returned by the ALB for `/error` and `/error/*`. |

| Output | Description |
| :--- | :--- |
| `alb_url` | Public HTTP endpoint serving private and public IPs from the EC2 pool. |
| `error_route_url` | Endpoint triggering the ALB fixed-response `404`. |
| `availability_zones_used` | List of regional AZs attached to the ALB. |
| `instance_public_ips` | Public IPs assigned to EC2 instances (blocked from direct inbound access). |
| `ssm_session_commands` | Ready-to-run `aws ssm start-session` commands for keyless shell access. |

## Verification

```bash
# 1. Confirm ALB forwards to healthy EC2 instances and rotates private/public IPs
curl -s "$(terraform -chdir=terraform output -raw alb_url)"

# 2. Confirm /error returns HTTP 404 directly from the ALB with custom HTML
curl -i "$(terraform -chdir=terraform output -raw error_route_url)"

# 3. Confirm direct HTTP access to an EC2 public IP times out (blocked by ec2-sg)
curl --max-time 5 "http://$(terraform -chdir=terraform output -json instance_public_ips | jq -r '.[0]')"
```
