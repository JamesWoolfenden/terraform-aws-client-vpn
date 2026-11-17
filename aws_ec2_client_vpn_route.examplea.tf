resource "aws_ec2_client_vpn_route" "examplea" {
  for_each               = var.routes
  client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.examplea.id
  destination_cidr_block = each.value.destination_cidr_block
  target_vpc_subnet_id   = aws_ec2_client_vpn_network_association.examplea[each.value.target_vpc_subnet_id].subnet_id
  description            = each.key
}
