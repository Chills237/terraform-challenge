# ============================================================
# Production Environment — calls the webserver-cluster module
# ============================================================
# NOTE: Do NOT apply this unless intentional — t2.medium costs more
# Deploy:   terraform init && terraform apply
# Destroy:  terraform destroy
# ============================================================

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

module "webserver_cluster" {
  source = "../../../../modules/services/webserver-cluster"

  cluster_name  = "webservers-production"
  instance_type = "t2.medium"
  min_size      = 4
  max_size      = 10
}

output "alb_dns_name" {
  value       = module.webserver_cluster.alb_dns_name
  description = "The domain name of the production load balancer"
}
