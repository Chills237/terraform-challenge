# Building Reusable Infrastructure with Terraform Modules

*How to stop copy-pasting Terraform code and start writing infrastructure that actually scales*

---

If you have been writing Terraform for more than a week, you have probably noticed yourself repeating things. The same security group pattern. The same load balancer setup. The same ASG configuration, tweaked slightly for each environment. It works — until you need to change something, and you are doing it in five places at once.

Modules are the answer. They are how professional infrastructure teams write Terraform that is maintainable, testable, and shareable. Today I built my first one from scratch, and the difference is significant enough that I want to break it down properly.

---

## What a Module Actually Is

A Terraform module is not a special construct. It is a directory containing `.tf` files. That is it. You have already been writing modules — your root configuration is itself a module. The distinction that matters is *reusable* modules: directories whose code is designed to be called from multiple places with different inputs.

The layout convention looks like this:

```
modules/
└── services/
    └── webserver-cluster/
        ├── main.tf
        ├── variables.tf
        ├── outputs.tf
        └── README.md
```

The `modules/` directory holds the reusable logic. You never run `terraform apply` from inside it. Instead, you create *calling configurations* — separate root modules that reference it:

```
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

The `live/` directories are where you actually run Terraform commands. They contain no resource definitions — just a `module` block pointing at your reusable module with environment-specific inputs.

---

## Module Inputs: Making Your Module Configurable

Every value that might differ between environments belongs in a variable. In your module's `variables.tf`:

```hcl
variable "cluster_name" {
  description = "The name to use for all cluster resources"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the cluster"
  type        = string
  default     = "t2.micro"
}

variable "min_size" {
  description = "Minimum number of EC2 instances in the ASG"
  type        = number
}

variable "max_size" {
  description = "Maximum number of EC2 instances in the ASG"
  type        = number
}

variable "server_port" {
  description = "Port the server uses for HTTP requests"
  type        = number
  default     = 8080
}
```

A few decisions worth noting here:

- `cluster_name` has no default — it is required. Every deployment must name itself explicitly. This is intentional: it forces the caller to think about naming, and it is what you use to namespace all your resources so dev and production don't collide in the same AWS account.
- `instance_type` defaults to `t2.micro` because that is the sensible starting point. Production can override it.
- `min_size` and `max_size` have no defaults — capacity decisions should always be explicit.

Inside `main.tf`, you never hardcode values. Everything configurable flows through a variable:

```hcl
resource "aws_autoscaling_group" "example" {
  name     = var.cluster_name
  min_size = var.min_size
  max_size = var.max_size
  # ...
}
```

All resource names are prefixed with `var.cluster_name`. This is what prevents resource name collisions when you deploy the same module twice in the same AWS account.

---

## Module Outputs: Exposing What Consumers Need

A module is a black box by design. The caller cannot reference resources inside it directly — they can only access what the module explicitly exposes through outputs.

In `outputs.tf`:

```hcl
output "alb_dns_name" {
  value       = aws_lb.example.dns_name
  description = "The domain name of the load balancer"
}

output "asg_name" {
  value       = aws_autoscaling_group.example.name
  description = "The name of the Auto Scaling Group"
}

output "alb_security_group_id" {
  value       = aws_security_group.alb.id
  description = "The ID of the ALB security group"
}
```

In the calling configuration, you reference module outputs using `module.<module_name>.<output_name>`:

```hcl
output "alb_dns_name" {
  value = module.webserver_cluster.alb_dns_name
}
```

The rule of thumb: expose anything another module or root configuration might need to reference. You can always add outputs later — you cannot easily remove them without breaking callers.

---

## The Calling Pattern

Here is the dev environment calling configuration in full:

```hcl
module "webserver_cluster" {
  source = "../../../../modules/services/webserver-cluster"

  cluster_name  = "webservers-dev"
  instance_type = "t2.micro"
  min_size      = 2
  max_size      = 4
}
```

And production:

```hcl
module "webserver_cluster" {
  source = "../../../../modules/services/webserver-cluster"

  cluster_name  = "webservers-production"
  instance_type = "t2.medium"
  min_size      = 4
  max_size      = 10
}
```

Same module. Different inputs. Zero code duplication. When you need to change how the cluster works — update the health check interval, change the AMI filter, add a new resource — you change it in one place and both environments pick it up.

This is the point of modules.

---

## A Security Issue Worth Calling Out

When I first deployed this cluster, I hit a 502 Bad Gateway from the ALB. The issue was in the instance security group ingress rule. My original code looked like this:

```hcl
# Wrong — opens instances to the entire internet
ingress {
  from_port   = var.server_port
  to_port     = var.server_port
  protocol    = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
}
```

The instances were accessible from anywhere, not just from the ALB. The fix is to reference the ALB security group directly:

```hcl
# Correct — instances only accept traffic from the ALB
ingress {
  from_port       = var.server_port
  to_port         = var.server_port
  protocol        = "tcp"
  security_groups = [aws_security_group.alb.id]
}
```

This is not just a 502 fix — it is the correct security posture. Your instances should never be reachable from the public internet. All traffic should route through the load balancer, which is the only thing that needs a public-facing ingress rule.

---

## What Makes a Good Module

A useful module has three properties:

**1. It is focused.** One module, one concern. A `webserver-cluster` module deploys a web server cluster. It does not also manage DNS records or S3 buckets. If a module is doing too many things, split it.

**2. It exposes the right inputs.** Too few inputs means callers cannot configure it for their use case. Too many inputs means callers have to make decisions they should not have to make. A good module makes the common case easy and the edge case possible.

**3. It has a README.** Document what the module creates, what inputs it accepts, what outputs it exposes, and any prerequisites (like needing a default VPC). Future you will thank present you.

---

## The Default VPC Problem

One thing not covered in the textbook: AWS accounts created after a certain point may not have a default VPC. When your module uses `data "aws_vpc" { default = true }` and no default VPC exists, you will get:

```
Error: no matching EC2 VPC found
```

The fix is a one-time command:

```bash
aws ec2 create-default-vpc --region us-east-1
```

Run it once per region, and your data source will work.

---

## What I Shipped Today

- A fully reusable `webserver-cluster` module with inputs, outputs, and a README
- Dev environment: 2–4 × t2.micro, deployed and verified via ALB URL
- Production configuration: 4–10 × t2.medium, written and reviewed (not applied)
- Debugged three real errors: missing VPC, 502 from incorrect SG rules, duplicate resource block

Modules are the single most important abstraction in Terraform. Everything else — workspaces, remote state, the registry — builds on top of them. Get comfortable here and the rest of it clicks.

---

*This is Day 8 of my 30-Day Terraform Challenge, working through Terraform: Up & Running by Yevgeniy Brikman.*
