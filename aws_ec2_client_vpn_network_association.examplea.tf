resource "aws_ec2_client_vpn_network_association" "examplea" {
  for_each               = toset(var.subnet_ids)
  client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.examplea.id
  subnet_id              = each.value
}
