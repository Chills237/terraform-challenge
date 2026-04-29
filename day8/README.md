# webserver-cluster Module

Deploys a highly available web server cluster on AWS using an Auto Scaling Group behind an Application Load Balancer.

## What This Module Creates

- Launch Template (Amazon Linux 2023, busybox httpd)
- Auto Scaling Group with configurable min/max instances
- Application Load Balancer (public-facing, port 80)
- ALB Listener + Target Group + Listener Rule
- Two Security Groups:
  - ALB SG: accepts traffic from the internet on port 80
  - Instance SG: accepts traffic **only from the ALB** on `server_port`

## Usage

```hcl
module "webserver_cluster" {
  source = "../../../../modules/services/webserver-cluster"

  cluster_name  = "webservers-dev"
  instance_type = "t2.micro"
  min_size      = 2
  max_size      = 4
}

output "alb_dns_name" {
  value = module.webserver_cluster.alb_dns_name
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| cluster_name | Name prefix for all resources | string | — | yes |
| instance_type | EC2 instance type | string | t2.micro | no |
| min_size | Minimum ASG instances | number | — | yes |
| max_size | Maximum ASG instances | number | — | yes |
| server_port | Port for the HTTP server | number | 8080 | no |

## Outputs

| Name | Description |
|------|-------------|
| alb_dns_name | DNS name of the load balancer |
| asg_name | Name of the Auto Scaling Group |
| alb_security_group_id | ID of the ALB security group |

## Prerequisites

This module uses the default VPC. If your account doesn't have one:

```bash
aws ec2 create-default-vpc --region us-east-1
```
