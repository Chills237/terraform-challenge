# Day 8 Lab Documentation — Terraform Modules
Name: Chris Ian Kimathi Gitonga | Reg: Bus-242-121/2022
Date: April 2025 | Environment: AWS us-east-1, Terraform CLI latest, AWS Provider v6

---

## Objective

Package a web server cluster into a reusable Terraform module and deploy it across two environments (dev and production) using the same module code with different inputs.

---

## Directory Structure

The lab followed the standard Terraform module layout:

```
modules/
└── services/
    └── webserver-cluster/
        ├── main.tf
        ├── variables.tf
        ├── outputs.tf
        └── README.md

live/
├── dev/
│   └── services/
│       └── webserver-cluster/
│           └── main.tf
└── production/
    └── services/
        └── webserver-cluster/
            └── main.tf
```

The `modules/` directory contains the reusable logic. The `live/` directory contains calling configurations — one per environment. Neither environment contains resource definitions; they only pass inputs to the module.

---

## Step 1 — Restore the Default VPC

My AWS account had no default VPC, which caused a `no matching VPC found` error on the `aws_vpc` data source.

Fix:
```bash
aws ec2 create-default-vpc --region us-east-1
```

> Screenshot — Default VPC created in AWS Console (VPC dashboard)
> `[ insert screenshot here ]`

---

## Step 2 — Build the Module

`variables.tf` defines five inputs: `cluster_name`, `instance_type` (default `t2.micro`), `min_size`, `max_size`, and `server_port` (default `8080`). Every configurable value flows through a variable — no hardcoded strings in `main.tf`.

`main.tf` provisions:
- Data sources: default VPC, default subnets, latest Amazon Linux 2023 AMI
- Two security groups: ALB SG (open to internet on port 80) and Instance SG (accepts traffic only from the ALB security group, not from `0.0.0.0/0`)
- A Launch Template running busybox httpd via `user_data`
- An Auto Scaling Group with `health_check_type = "ELB"` attached to the target group
- An Application Load Balancer, Listener, Target Group, and Listener Rule

All resource names are prefixed with `var.cluster_name` to prevent collisions between dev and production deployments.

`outputs.tf` exposes: `alb_dns_name`, `asg_name`, `alb_security_group_id`.

---

## Step 3 — Deploy the Dev Environment

From `live/dev/services/webserver-cluster/`:

```bash
terraform init
terraform apply
```

> Screenshot — `terraform init` output showing module sourcing
> `[ insert screenshot here ]`

> Screenshot — `terraform apply` plan summary (resources to create)
> `[ insert screenshot here ]`

> Screenshot — ALB DNS name in `apply` output
> `[ insert screenshot here ]`

> Screenshot — Browser showing response from the cluster via ALB URL
> `[ insert screenshot here ]`
![alt text](image.png)

---

## Step 4 — Review the Production Configuration

The production caller (`live/production/services/webserver-cluster/main.tf`) uses the same module, different inputs:

| Input | Dev | Production |
|---|---|---|
| `cluster_name` | webservers-dev | webservers-production |
| `instance_type` | t2.micro | t2.medium |
| `min_size` | 2 | 4 |
| `max_size` | 4 | 10 |

Zero module code changes required. This is the core value of the abstraction.

---

## Step 5 — Destroy

```bash
terraform destroy
```

> Screenshot — `terraform destroy` completion
> `[ insert screenshot here ]`

All resources confirmed removed from the AWS Console.

---

## Issues Encountered

| # | Error | Fix |
|---|---|---|
| 1 | `no matching EC2 VPC found` | Ran `aws ec2 create-default-vpc --region us-east-1` |
| 2 | `502 Bad Gateway` from ALB | Instance SG was using `cidr_blocks = ["0.0.0.0/0"]` instead of `security_groups = [aws_security_group.alb.id]` |
| 3 | `Duplicate resource error` | Replaced the existing SG block instead of adding a second one |

---

## Key Takeaways

- A Terraform module is just a directory with `.tf` files — the `source` argument in the calling config points to it
- Modules accept inputs through `variable` blocks and expose values through `output` blocks
- Instance security groups should reference the ALB security group ID, not open CIDR ranges — this was the root cause of the 502 error
- All resource names must be namespaced (prefixed with `cluster_name`) when the same module is called from multiple environments in the same AWS account
- `terraform init` must be re-run after adding or changing a `module` block

---

Word count: ~590
