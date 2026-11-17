output "endpoint" {
  description = "The Client VPN endpoint"
  value       = aws_ec2_client_vpn_endpoint.examplea
}

output "network_associations" {
  description = "Client VPN subnet associations, keyed by subnet ID"
  value       = aws_ec2_client_vpn_network_association.examplea
}

output "authorization_rules" {
  description = "Client VPN authorization rules, keyed by rule name"
  value       = aws_ec2_client_vpn_authorization_rule.examplea
}

output "routes" {
  description = "Client VPN routes, keyed by route name"
  value       = aws_ec2_client_vpn_route.examplea
}

output "log_group" {
  description = "CloudWatch log group receiving Client VPN connection logs"
  value       = aws_cloudwatch_log_group.examplea
}

output "log_stream" {
  description = "CloudWatch log stream receiving Client VPN connection logs"
  value       = aws_cloudwatch_log_stream.examplea
}

output "instance_connect_endpoint" {
  description = "The EC2 Instance Connect endpoint (empty list when create_instance_connect_endpoint is false)"
  value       = aws_ec2_instance_connect_endpoint.examplea
}
