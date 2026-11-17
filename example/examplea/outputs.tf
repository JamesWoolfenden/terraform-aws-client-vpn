output "endpoint" {
  description = "The Client VPN endpoint"
  value       = module.client_vpn.endpoint
}

output "log_group" {
  description = "The Client VPN connection log group"
  value       = module.client_vpn.log_group
}

output "instance_connect_endpoint" {
  description = "The EC2 Instance Connect endpoint"
  value       = module.client_vpn.instance_connect_endpoint
}
