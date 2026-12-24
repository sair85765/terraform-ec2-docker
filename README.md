## INTRO:

A **Terraform project** that provisions AWS infrastructure as code — specifically an EC2 instance configured to run Docker, with network access opened for SSH and HTTP.

## Its purpose

To demonstrate **Infrastructure as Code (IaC)** in practice: instead of manually clicking through the AWS console to launch a server, open firewall ports, and install software, you declare everything in code files and let Terraform build it reproducibly.

The specific goals:

- **Reproducibility** — anyone can clone the repo and get an identical environment
- **Automation** — Docker installs itself on boot, no manual setup after provisioning
- **Safety** — SSH is restricted by a variable, not left wide open by default
- **Cleanup** — one `terraform destroy` removes everything, no orphaned AWS charges

## How it's done (in general)

**Terraform** reads `.tf` files that declare *what* you want, compares them against *what currently exists* in AWS, and makes the minimum changes needed to match.

The project has three moving parts:

1. **Network layer** — a Security Group acts as a firewall, allowing inbound traffic on port 22 (SSH) and port 80 (HTTP), and all outbound traffic.

2. **Compute layer** — an EC2 instance is launched from an Amazon Linux 2023 AMI. The AMI isn't hardcoded; Terraform queries AWS for the latest one at plan time, so it stays current across regions.

3. **Bootstrap layer** — a `user_data` script is embedded in the instance definition. AWS runs it automatically on first boot, installing Docker, enabling the service, and starting an Nginx container on port 80 as a smoke test.

Configuration values (region, instance size, key pair, SSH allowlist) are separated into variables so the same code works across environments. State — Terraform's record of what it created — lives locally but is gitignored because it contains sensitive data. A lock file pins the AWS provider version so everyone gets identical behavior.

## The workflow in one breath

Write the `.tf` files → supply variable values → `terraform init` (download provider) → `terraform plan` (preview) → `terraform apply` (build) → verify the instance is reachable and Docker is running → `terraform destroy` (tear down).

## Why it matters

This is the foundational pattern behind real cloud infrastructure: declarative config, version-controlled, automated bootstrapping, and repeatable across environments. The same structure scales from one EC2 instance to entire production architectures — you just add more resource blocks.
