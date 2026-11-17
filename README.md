# terraform-aws-client-vpn

[![Build Status](https://github.com/JamesWoolfenden/terraform-aws-client-vpn/workflows/Verify/badge.svg?branch=main)](https://github.com/JamesWoolfenden/terraform-aws-client-vpn)
[![Latest Release](https://img.shields.io/github/release/JamesWoolfenden/terraform-aws-client-vpn.svg)](https://github.com/JamesWoolfenden/terraform-aws-client-vpn/releases/latest)
[![GitHub tag (latest SemVer)](https://img.shields.io/github/tag/JamesWoolfenden/terraform-aws-client-vpn.svg?label=latest)](https://github.com/JamesWoolfenden/terraform-aws-client-vpn/releases/latest)
![Terraform Version](https://img.shields.io/badge/tf-%3E%3D1.5.0-blue.svg)
[![pre-commit](https://img.shields.io/badge/pre--commit-enabled-brightgreen?logo=pre-commit&logoColor=white)](https://github.com/pre-commit/pre-commit)

Terraform module for AWS Client VPN. It creates a Client VPN endpoint, its subnet associations,
authorization rules, optional extra routes, the CloudWatch log group and stream for connection
logging, and an optional EC2 Instance Connect endpoint for private SSH/RDP access to instances.

Secure defaults: connection logging on to a KMS-encrypted, deletion-protected log group retained for a
year, mutual certificate authentication, split tunnel, 8 hour sessions with forced disconnect on timeout,
client route enforcement, a login banner, the self-service portal disabled, authorization rules that
require an access group unless `authorize_all_groups` is explicitly set, no 0.0.0.0/0 routes, and
client IP preservation on the Instance Connect endpoint.

---

It's 100% Open Source and licensed under the [APACHE2](LICENSE).

## Usage

Include this repository as a module in your existing Terraform code:

```hcl
module "client_vpn" {
  source                     = "JamesWoolfenden/client-vpn/aws"
  version                    = "0.0.1"
  common_tags                = var.common_tags
  name                       = "examplea"
  server_certificate_arn     = aws_acm_certificate.server.arn
  root_certificate_chain_arn = aws_acm_certificate.client_root.arn
  vpc_id                     = var.vpc_id
  subnet_ids                 = var.private_subnet_ids
  security_group_ids         = [aws_security_group.client_vpn.id]
  log_kms_key_arn            = aws_kms_key.logs.arn

  authorization_rules = {
    "vpc-engineering" = {
      target_network_cidr = "10.0.0.0/16"
      access_group_id     = "engineering"
    }
  }
}
```

A fuller example, including supporting resources, is in the **example/examplea** folder.

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Requirements

No requirements.

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_cloudwatch_log_group.examplea](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group) | resource |
| [aws_cloudwatch_log_stream.examplea](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_stream) | resource |
| [aws_ec2_client_vpn_authorization_rule.examplea](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ec2_client_vpn_authorization_rule) | resource |
| [aws_ec2_client_vpn_endpoint.examplea](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ec2_client_vpn_endpoint) | resource |
| [aws_ec2_client_vpn_network_association.examplea](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ec2_client_vpn_network_association) | resource |
| [aws_ec2_client_vpn_route.examplea](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ec2_client_vpn_route) | resource |
| [aws_ec2_instance_connect_endpoint.examplea](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ec2_instance_connect_endpoint) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_active_directory_id"></a> [active\_directory\_id](#input\_active\_directory\_id) | Directory Service directory ID (directory-service-authentication) | `string` | `null` | no |
| <a name="input_authentication_type"></a> [authentication\_type](#input\_authentication\_type) | Client authentication: certificate-authentication, federated-authentication or directory-service-authentication | `string` | `"certificate-authentication"` | no |
| <a name="input_authorization_rules"></a> [authorization\_rules](#input\_authorization\_rules) | Authorization rules keyed by description. Prefer access\_group\_id; authorize\_all\_groups defaults to false | <pre>map(object({<br/>    target_network_cidr  = string<br/>    access_group_id      = optional(string)<br/>    authorize_all_groups = optional(bool, false)<br/>  }))</pre> | n/a | yes |
| <a name="input_client_cidr_block"></a> [client\_cidr\_block](#input\_client\_cidr\_block) | IPv4 CIDR (/12 to /22) from which client addresses are allocated; must not overlap the VPC | `string` | `"172.16.0.0/22"` | no |
| <a name="input_client_connect_lambda_arn"></a> [client\_connect\_lambda\_arn](#input\_client\_connect\_lambda\_arn) | Lambda ARN invoked to authorise new connections (client connect handler); null disables the handler | `string` | `null` | no |
| <a name="input_client_route_enforcement"></a> [client\_route\_enforcement](#input\_client\_route\_enforcement) | Enforce endpoint routes on clients so they cannot be overridden locally | `bool` | `true` | no |
| <a name="input_common_tags"></a> [common\_tags](#input\_common\_tags) | This is to help you add tags to your cloud objects | `map(any)` | n/a | yes |
| <a name="input_connection_log_enabled"></a> [connection\_log\_enabled](#input\_connection\_log\_enabled) | Log client connection attempts to CloudWatch | `bool` | `true` | no |
| <a name="input_create_instance_connect_endpoint"></a> [create\_instance\_connect\_endpoint](#input\_create\_instance\_connect\_endpoint) | Create an EC2 Instance Connect endpoint for private SSH/RDP access | `bool` | `false` | no |
| <a name="input_disconnect_on_session_timeout"></a> [disconnect\_on\_session\_timeout](#input\_disconnect\_on\_session\_timeout) | Force clients to disconnect, rather than silently reconnect, when the session times out | `bool` | `true` | no |
| <a name="input_dns_servers"></a> [dns\_servers](#input\_dns\_servers) | Up to two DNS server IPs pushed to clients (null uses the VPC resolver) | `list(string)` | `null` | no |
| <a name="input_instance_connect_preserve_client_ip"></a> [instance\_connect\_preserve\_client\_ip](#input\_instance\_connect\_preserve\_client\_ip) | Preserve the client source IP when connecting through the Instance Connect endpoint (keeps audit trails accurate) | `bool` | `true` | no |
| <a name="input_instance_connect_security_group_ids"></a> [instance\_connect\_security\_group\_ids](#input\_instance\_connect\_security\_group\_ids) | Security groups for the EC2 Instance Connect endpoint | `list(string)` | `null` | no |
| <a name="input_instance_connect_subnet_id"></a> [instance\_connect\_subnet\_id](#input\_instance\_connect\_subnet\_id) | Subnet for the EC2 Instance Connect endpoint | `string` | `null` | no |
| <a name="input_log_deletion_protection_enabled"></a> [log\_deletion\_protection\_enabled](#input\_log\_deletion\_protection\_enabled) | Protect the connection log group from deletion | `bool` | `true` | no |
| <a name="input_log_kms_key_arn"></a> [log\_kms\_key\_arn](#input\_log\_kms\_key\_arn) | KMS key ARN used to encrypt the connection log group | `string` | n/a | yes |
| <a name="input_log_retention_in_days"></a> [log\_retention\_in\_days](#input\_log\_retention\_in\_days) | Retention for the connection log group | `number` | `365` | no |
| <a name="input_login_banner_text"></a> [login\_banner\_text](#input\_login\_banner\_text) | Banner shown to clients when a session is established | `string` | `"Authorised use only. Activity on this connection is logged and monitored."` | no |
| <a name="input_name"></a> [name](#input\_name) | Name used for the Client VPN endpoint and related resources | `string` | n/a | yes |
| <a name="input_root_certificate_chain_arn"></a> [root\_certificate\_chain\_arn](#input\_root\_certificate\_chain\_arn) | ACM ARN of the client root certificate chain (certificate-authentication) | `string` | `null` | no |
| <a name="input_routes"></a> [routes](#input\_routes) | Additional routes keyed by description; target\_vpc\_subnet\_id must be one of subnet\_ids | <pre>map(object({<br/>    destination_cidr_block = string<br/>    target_vpc_subnet_id   = string<br/>  }))</pre> | `{}` | no |
| <a name="input_saml_provider_arn"></a> [saml\_provider\_arn](#input\_saml\_provider\_arn) | IAM SAML provider ARN (federated-authentication) | `string` | `null` | no |
| <a name="input_security_group_ids"></a> [security\_group\_ids](#input\_security\_group\_ids) | Security groups applied to the endpoint's target network associations | `list(string)` | n/a | yes |
| <a name="input_self_service_portal"></a> [self\_service\_portal](#input\_self\_service\_portal) | Enable the self-service portal: enabled or disabled | `string` | `"disabled"` | no |
| <a name="input_self_service_saml_provider_arn"></a> [self\_service\_saml\_provider\_arn](#input\_self\_service\_saml\_provider\_arn) | IAM SAML provider ARN for the self-service portal (federated-authentication) | `string` | `null` | no |
| <a name="input_server_certificate_arn"></a> [server\_certificate\_arn](#input\_server\_certificate\_arn) | ACM certificate ARN presented by the VPN server | `string` | n/a | yes |
| <a name="input_session_timeout_hours"></a> [session\_timeout\_hours](#input\_session\_timeout\_hours) | Maximum VPN session duration in hours | `number` | `8` | no |
| <a name="input_split_tunnel"></a> [split\_tunnel](#input\_split\_tunnel) | Only route VPC-bound traffic through the tunnel | `bool` | `true` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | Subnets associated with the endpoint (one per AZ for high availability) | `list(string)` | n/a | yes |
| <a name="input_transport_protocol"></a> [transport\_protocol](#input\_transport\_protocol) | Transport protocol: udp or tcp | `string` | `"udp"` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC the endpoint security groups belong to | `string` | n/a | yes |
| <a name="input_vpn_port"></a> [vpn\_port](#input\_vpn\_port) | Port the VPN listens on: 443 or 1194 | `number` | `443` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_authorization_rules"></a> [authorization\_rules](#output\_authorization\_rules) | Client VPN authorization rules, keyed by rule name |
| <a name="output_endpoint"></a> [endpoint](#output\_endpoint) | The Client VPN endpoint |
| <a name="output_instance_connect_endpoint"></a> [instance\_connect\_endpoint](#output\_instance\_connect\_endpoint) | The EC2 Instance Connect endpoint (empty list when create\_instance\_connect\_endpoint is false) |
| <a name="output_log_group"></a> [log\_group](#output\_log\_group) | CloudWatch log group receiving Client VPN connection logs |
| <a name="output_log_stream"></a> [log\_stream](#output\_log\_stream) | CloudWatch log stream receiving Client VPN connection logs |
| <a name="output_network_associations"></a> [network\_associations](#output\_network\_associations) | Client VPN subnet associations, keyed by subnet ID |
| <a name="output_routes"></a> [routes](#output\_routes) | Client VPN routes, keyed by route name |
<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->

## Policy

This is the policy required to build this project:

<!-- BEGINNING OF PRE-COMMIT-PIKE DOCS HOOK -->
The Terraform resource required is:

```golang
# apply role — full permissions for terraform apply
resource "aws_iam_policy" "terraform_pike" {
  name_prefix = "terraform_pike"
  path        = "/"
  description = "Pike Autogenerated policy from IAC"

  policy = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "VisualEditor0",
            "Effect": "Allow",
            "Action": [
                "ec2:AssociateClientVpnTargetNetwork",
                "ec2:CreateClientVpnEndpoint",
                "ec2:CreateClientVpnRoute",
                "ec2:CreateInstanceConnectEndpoint",
                "ec2:CreateNetworkInterface",
                "ec2:CreateTags",
                "ec2:DeleteClientVpnEndpoint",
                "ec2:DeleteClientVpnRoute",
                "ec2:DeleteInstanceConnectEndpoint",
                "ec2:DeleteTags",
                "ec2:DescribeAccountAttributes",
                "ec2:DescribeClientVpnAuthorizationRules",
                "ec2:DescribeClientVpnEndpoints",
                "ec2:DescribeClientVpnRoutes",
                "ec2:DescribeInstanceConnectEndpoints",
                "ec2:DisassociateClientVpnTargetNetwork",
                "ec2:ModifyClientVpnEndpoint"
            ],
            "Resource": [
                "*"
            ]
        },
        {
            "Sid": "VisualEditor1",
            "Effect": "Allow",
            "Action": [
                "iam:CreateServiceLinkedRole"
            ],
            "Resource": [
                "*"
            ]
        },
        {
            "Sid": "VisualEditor2",
            "Effect": "Allow",
            "Action": [
                "logs:AssociateKmsKey",
                "logs:CreateLogGroup",
                "logs:CreateLogStream",
                "logs:DeleteLogGroup",
                "logs:DeleteLogStream",
                "logs:DeleteRetentionPolicy",
                "logs:DescribeLogGroups",
                "logs:DescribeLogStreams",
                "logs:DisassociateKmsKey",
                "logs:ListTagsForResource",
                "logs:ListTagsLogGroup",
                "logs:PutRetentionPolicy",
                "logs:TagLogGroup",
                "logs:UntagLogGroup"
            ],
            "Resource": [
                "*"
            ]
        }
    ]
})
}

# plan role — read-only permissions for terraform plan
resource "aws_iam_policy" "terraform_pike_plan" {
  name_prefix = "terraform_pike_plan"
  path        = "/"
  description = "Pike Autogenerated policy from IAC"

  policy = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "VisualEditor0",
            "Effect": "Allow",
            "Action": [
                "ec2:DescribeClientVpnAuthorizationRules",
                "ec2:DescribeInstanceConnectEndpoints"
            ],
            "Resource": [
                "*"
            ]
        }
    ]
})
}


```
<!-- END OF PRE-COMMIT-PIKE DOCS HOOK -->

## Help

**Got a question?**

File a GitHub [issue](https://github.com/JamesWoolfenden/terraform-aws-client-vpn/issues).

## Contributing

### Bug Reports & Feature Requests

Please use the [issue tracker](https://github.com/JamesWoolfenden/terraform-aws-client-vpn/issues) to report any bugs or file feature requests.

## Copyrights

Copyright © 2019-2026 James Woolfenden

## License

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)

See [LICENSE](LICENSE) for full details.

Licensed to the Apache Software Foundation (ASF) under one
or more contributor license agreements. See the NOTICE file
distributed with this work for additional information
regarding copyright ownership. The ASF licenses this file
to you under the Apache License, Version 2.0 (the
"License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at

<https://www.apache.org/licenses/LICENSE-2.0>

Unless required by applicable law or agreed to in writing,
software distributed under the License is distributed on an
"AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
KIND, either express or implied. See the License for the
specific language governing permissions and limitations
under the License.

### Contributors

[![James Woolfenden][jameswoolfenden_avatar]][jameswoolfenden_homepage]<br/>[James Woolfenden][jameswoolfenden_homepage]

[jameswoolfenden_homepage]: https://github.com/jameswoolfenden
[jameswoolfenden_avatar]: https://github.com/jameswoolfenden.png?size=150
