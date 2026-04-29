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

# Dev uses v0.0.2 — tests the latest module version
module "webserver_cluster" {
  source = "github.com/Chills237/terraform-challenge//modules/services/webserver-cluster?ref=v0.0.2"

  cluster_name  = "webservers-dev"
  instance_type = "t2.micro"
  min_size      = 2
  max_size      = 4

  custom_tags = {
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}

output "alb_dns_name" {
  value       = module.webserver_cluster.alb_dns_name
  description = "Hit this URL in your browser to verify the cluster is up"
}
