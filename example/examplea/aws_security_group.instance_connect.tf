resource "aws_security_group" "instance_connect" {
  name        = "${var.name}-eice"
  description = "EC2 Instance Connect endpoint"
  vpc_id      = data.aws_vpc.main.id

  egress {
    description = "SSH to instances in the VPC"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.main.cidr_block]
  }

  tags = var.common_tags
}
