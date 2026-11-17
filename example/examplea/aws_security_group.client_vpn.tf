resource "aws_security_group" "client_vpn" {
  name        = "${var.name}-client-vpn"
  description = "Client VPN target network associations"
  vpc_id      = data.aws_vpc.main.id

  egress {
    description = "HTTPS to workloads in the VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.main.cidr_block]
  }

  egress {
    description = "DNS to the VPC resolver"
    from_port   = 53
    to_port     = 53
    protocol    = "udp"
    cidr_blocks = [data.aws_vpc.main.cidr_block]
  }

  tags = var.common_tags
}
