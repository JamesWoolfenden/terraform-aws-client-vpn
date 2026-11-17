# holden:ignore:HLD_TF_026 example consumes the module from the repository root by design
module "client_vpn" {
  source                     = "../../"
  common_tags                = var.common_tags
  name                       = var.name
  server_certificate_arn     = data.aws_acm_certificate.server.arn
  root_certificate_chain_arn = data.aws_acm_certificate.client_root.arn
  vpc_id                     = data.aws_vpc.main.id
  subnet_ids                 = slice(sort(data.aws_subnets.private.ids), 0, 2)
  security_group_ids         = [aws_security_group.client_vpn.id]
  log_kms_key_arn            = aws_kms_key.logs.arn

  authorization_rules = {
    "vpc-engineering" = {
      target_network_cidr = data.aws_vpc.main.cidr_block
      access_group_id     = var.engineering_group_id
    }
  }

  routes = {
    "shared-services" = {
      destination_cidr_block = var.shared_services_cidr
      target_vpc_subnet_id   = sort(data.aws_subnets.private.ids)[0]
    }
  }

  create_instance_connect_endpoint    = true
  instance_connect_subnet_id          = sort(data.aws_subnets.private.ids)[0]
  instance_connect_security_group_ids = [aws_security_group.instance_connect.id]
}
