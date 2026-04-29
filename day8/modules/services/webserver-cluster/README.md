# webserver-cluster Module

Deploys a web server cluster behind an Application Load Balancer using an Auto Scaling Group.

## Usage

```hcl
module "webserver_cluster" {
  source = "../../modules/services/webserver-cluster"

  cluster_name  = "my-cluster"
  instance_type = "t2.micro"
  min_size      = 2
  max_size      = 4
}
```

## Inputs

| Name | Type | Default | Description |
|------|------|---------|-------------|
| cluster_name | string | — | Name prefix for all resources |
| instance_type | string | t2.micro | EC2 instance type |
| min_size | number | — | Minimum ASG instances |
| max_size | number | — | Maximum ASG instances |
| server_port | number | 8080 | HTTP port on instances |

## Outputs

| Name | Description |
|------|-------------|
| alb_dns_name | DNS name of the load balancer |
| asg_name | Name of the Auto Scaling Group |
| alb_security_group_id | Security group ID of the ALB |