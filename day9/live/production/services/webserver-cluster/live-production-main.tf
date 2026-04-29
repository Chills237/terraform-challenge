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

# Production stays pinned to v0.0.1 — the validated stable version.
# It does not get custom_tags because that input didn't exist in v0.0.1.
# When v0.0.2 is validated in dev, production is updated deliberately.
module "webserver_cluster" {
  source = "github.com/Chills237/terraform-challenge//modules/services/webserver-cluster?ref=v0.0.1"

  cluster_name  = "webservers-production"
  instance_type = "t2.medium"
  min_size      = 4
  max_size      = 10
}

output "alb_dns_name" {
  value       = module.webserver_cluster.alb_dns_name
  description = "The domain name of the production load balancer"
}
