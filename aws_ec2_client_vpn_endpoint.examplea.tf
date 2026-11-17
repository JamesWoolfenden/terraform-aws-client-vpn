resource "aws_ec2_client_vpn_endpoint" "examplea" {
  description                   = "Client VPN ${var.name}"
  server_certificate_arn        = var.server_certificate_arn
  client_cidr_block             = var.client_cidr_block
  vpc_id                        = var.vpc_id
  security_group_ids            = var.security_group_ids
  dns_servers                   = var.dns_servers
  split_tunnel                  = var.split_tunnel
  session_timeout_hours         = var.session_timeout_hours
  disconnect_on_session_timeout = var.disconnect_on_session_timeout
  transport_protocol            = var.transport_protocol
  vpn_port                      = var.vpn_port
  self_service_portal           = var.self_service_portal

  authentication_options {
    type                           = var.authentication_type
    root_certificate_chain_arn     = var.root_certificate_chain_arn
    saml_provider_arn              = var.saml_provider_arn
    self_service_saml_provider_arn = var.self_service_saml_provider_arn
    active_directory_id            = var.active_directory_id
  }

  connection_log_options {
    enabled               = var.connection_log_enabled
    cloudwatch_log_group  = aws_cloudwatch_log_group.examplea.name
    cloudwatch_log_stream = aws_cloudwatch_log_stream.examplea.name
  }

  client_connect_options {
    enabled             = local.client_connect_enabled
    lambda_function_arn = var.client_connect_lambda_arn
  }

  client_login_banner_options {
    enabled     = true
    banner_text = var.login_banner_text
  }

  client_route_enforcement_options {
    enforced = var.client_route_enforcement
  }

  tags = merge(var.common_tags, { Name = var.name })
}
