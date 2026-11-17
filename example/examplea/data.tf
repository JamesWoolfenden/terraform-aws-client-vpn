data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

data "aws_vpc" "main" {
  id = var.vpc_id
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.main.id]
  }
  tags = {
    Tier = "private"
  }
}

data "aws_acm_certificate" "server" {
  domain      = var.server_certificate_domain
  statuses    = ["ISSUED"]
  most_recent = true
}

data "aws_acm_certificate" "client_root" {
  domain      = var.client_root_certificate_domain
  statuses    = ["ISSUED"]
  most_recent = true
}
