resource "aws_ec2_client_vpn_authorization_rule" "examplea" {
  for_each               = var.authorization_rules
  client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.examplea.id
  target_network_cidr    = each.value.target_network_cidr
  access_group_id        = each.value.access_group_id
  authorize_all_groups   = each.value.authorize_all_groups ? true : null
  description            = each.key
}
