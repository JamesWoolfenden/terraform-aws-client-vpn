variable "common_tags" {
  description = "This is to help you add tags to your cloud objects"
  type        = map(any)

  validation {
    condition     = length(var.common_tags) <= 50
    error_message = "common_tags can hold at most 50 tags (the AWS per-resource limit)."
  }
}

variable "name" {
  description = "Name used for the Client VPN endpoint and related resources"
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{0,62}$", var.name))
    error_message = "name must start with a letter and contain only letters, digits and hyphens."
  }
}

variable "server_certificate_arn" {
  description = "ACM certificate ARN presented by the VPN server"
  type        = string

  validation {
    condition     = can(regex("^arn:aws[a-z-]*:acm:", var.server_certificate_arn))
    error_message = "server_certificate_arn must be an ACM certificate ARN."
  }
}

variable "client_cidr_block" {
  description = "IPv4 CIDR (/12 to /22) from which client addresses are allocated; must not overlap the VPC"
  type        = string
  default     = "172.16.0.0/22"

  validation {
    condition     = can(cidrhost(var.client_cidr_block, 0)) && tonumber(split("/", var.client_cidr_block)[1]) >= 12 && tonumber(split("/", var.client_cidr_block)[1]) <= 22
    error_message = "client_cidr_block must be an IPv4 CIDR between /12 and /22."
  }
}

variable "vpc_id" {
  description = "VPC the endpoint security groups belong to"
  type        = string

  validation {
    condition     = can(regex("^vpc-", var.vpc_id))
    error_message = "vpc_id must start with vpc-."
  }
}

variable "security_group_ids" {
  description = "Security groups applied to the endpoint's target network associations"
  type        = list(string)

  validation {
    condition     = length(var.security_group_ids) > 0 && alltrue([for s in var.security_group_ids : can(regex("^sg-", s))])
    error_message = "security_group_ids must be a non-empty list of security group IDs."
  }
}

variable "subnet_ids" {
  description = "Subnets associated with the endpoint (one per AZ for high availability)"
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) > 0 && alltrue([for s in var.subnet_ids : can(regex("^subnet-", s))])
    error_message = "subnet_ids must be a non-empty list of subnet IDs."
  }
}

variable "dns_servers" {
  description = "Up to two DNS server IPs pushed to clients (null uses the VPC resolver)"
  type        = list(string)
  default     = null

  validation {
    condition     = var.dns_servers == null || length(coalesce(var.dns_servers, [])) <= 2
    error_message = "dns_servers can contain at most two addresses."
  }
}

variable "split_tunnel" {
  description = "Only route VPC-bound traffic through the tunnel"
  type        = bool
  default     = true
}

variable "session_timeout_hours" {
  description = "Maximum VPN session duration in hours"
  type        = number
  default     = 8

  validation {
    condition     = contains([8, 10, 12, 24], var.session_timeout_hours)
    error_message = "session_timeout_hours must be 8, 10, 12 or 24."
  }
}

variable "disconnect_on_session_timeout" {
  description = "Force clients to disconnect, rather than silently reconnect, when the session times out"
  type        = bool
  default     = true
}

variable "transport_protocol" {
  description = "Transport protocol: udp or tcp"
  type        = string
  default     = "udp"

  validation {
    condition     = contains(["udp", "tcp"], var.transport_protocol)
    error_message = "transport_protocol must be udp or tcp."
  }
}

variable "vpn_port" {
  description = "Port the VPN listens on: 443 or 1194"
  type        = number
  default     = 443

  validation {
    condition     = contains([443, 1194], var.vpn_port)
    error_message = "vpn_port must be 443 or 1194."
  }
}

variable "self_service_portal" {
  description = "Enable the self-service portal: enabled or disabled"
  type        = string
  default     = "disabled"

  validation {
    condition     = contains(["enabled", "disabled"], var.self_service_portal)
    error_message = "self_service_portal must be enabled or disabled."
  }
}

variable "authentication_type" {
  description = "Client authentication: certificate-authentication, federated-authentication or directory-service-authentication"
  type        = string
  default     = "certificate-authentication"

  validation {
    condition     = contains(["certificate-authentication", "federated-authentication", "directory-service-authentication"], var.authentication_type)
    error_message = "authentication_type must be certificate-authentication, federated-authentication or directory-service-authentication."
  }
}

variable "root_certificate_chain_arn" {
  description = "ACM ARN of the client root certificate chain (certificate-authentication)"
  type        = string
  default     = null

  validation {
    condition     = var.root_certificate_chain_arn == null || can(regex("^arn:aws[a-z-]*:acm:", var.root_certificate_chain_arn))
    error_message = "root_certificate_chain_arn must be an ACM certificate ARN."
  }
}

variable "saml_provider_arn" {
  description = "IAM SAML provider ARN (federated-authentication)"
  type        = string
  default     = null

  validation {
    condition     = var.saml_provider_arn == null || can(regex("^arn:aws[a-z-]*:iam::[0-9]{12}:saml-provider/", var.saml_provider_arn))
    error_message = "saml_provider_arn must be an IAM SAML provider ARN."
  }
}

variable "self_service_saml_provider_arn" {
  description = "IAM SAML provider ARN for the self-service portal (federated-authentication)"
  type        = string
  default     = null

  validation {
    condition     = var.self_service_saml_provider_arn == null || can(regex("^arn:aws[a-z-]*:iam::[0-9]{12}:saml-provider/", var.self_service_saml_provider_arn))
    error_message = "self_service_saml_provider_arn must be an IAM SAML provider ARN."
  }
}

variable "active_directory_id" {
  description = "Directory Service directory ID (directory-service-authentication)"
  type        = string
  default     = null

  validation {
    condition     = var.active_directory_id == null || can(regex("^d-[0-9a-f]{10}$", var.active_directory_id))
    error_message = "active_directory_id must look like d-1234567890."
  }
}

variable "connection_log_enabled" {
  description = "Log client connection attempts to CloudWatch"
  type        = bool
  default     = true
}

variable "log_retention_in_days" {
  description = "Retention for the connection log group"
  type        = number
  default     = 365

  validation {
    condition     = contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.log_retention_in_days)
    error_message = "log_retention_in_days must be a CloudWatch supported retention value."
  }
}

variable "log_kms_key_arn" {
  description = "KMS key ARN used to encrypt the connection log group"
  type        = string

  validation {
    condition     = can(regex("^arn:aws[a-z-]*:kms:", var.log_kms_key_arn))
    error_message = "log_kms_key_arn must be a KMS key ARN."
  }
}

variable "log_deletion_protection_enabled" {
  description = "Protect the connection log group from deletion"
  type        = bool
  default     = true
}

variable "client_connect_lambda_arn" {
  description = "Lambda ARN invoked to authorise new connections (client connect handler); null disables the handler"
  type        = string
  default     = null

  validation {
    condition     = var.client_connect_lambda_arn == null || can(regex("^arn:aws[a-z-]*:lambda:", var.client_connect_lambda_arn))
    error_message = "client_connect_lambda_arn must be a Lambda function ARN."
  }
}

variable "login_banner_text" {
  description = "Banner shown to clients when a session is established"
  type        = string
  default     = "Authorised use only. Activity on this connection is logged and monitored."

  validation {
    condition     = length(var.login_banner_text) > 0 && length(var.login_banner_text) <= 1400
    error_message = "login_banner_text must be 1-1400 characters."
  }
}

variable "client_route_enforcement" {
  description = "Enforce endpoint routes on clients so they cannot be overridden locally"
  type        = bool
  default     = true
}

variable "authorization_rules" {
  description = "Authorization rules keyed by description. Prefer access_group_id; authorize_all_groups defaults to false"
  type = map(object({
    target_network_cidr  = string
    access_group_id      = optional(string)
    authorize_all_groups = optional(bool, false)
  }))

  validation {
    condition     = length(var.authorization_rules) > 0 && alltrue([for r in var.authorization_rules : can(cidrhost(r.target_network_cidr, 0)) && (r.access_group_id != null || r.authorize_all_groups)])
    error_message = "Each authorization rule needs a valid target_network_cidr and either an access_group_id or authorize_all_groups = true."
  }
}

variable "routes" {
  description = "Additional routes keyed by description; target_vpc_subnet_id must be one of subnet_ids"
  type = map(object({
    destination_cidr_block = string
    target_vpc_subnet_id   = string
  }))
  default = {}

  validation {
    condition     = alltrue([for r in var.routes : can(cidrhost(r.destination_cidr_block, 0)) && r.destination_cidr_block != "0.0.0.0/0"])
    error_message = "Each route needs a valid destination_cidr_block; a 0.0.0.0/0 default route is not allowed (use split tunnel)."
  }
}

variable "create_instance_connect_endpoint" {
  description = "Create an EC2 Instance Connect endpoint for private SSH/RDP access"
  type        = bool
  default     = false
}

variable "instance_connect_subnet_id" {
  description = "Subnet for the EC2 Instance Connect endpoint"
  type        = string
  default     = null

  validation {
    condition     = var.instance_connect_subnet_id == null || can(regex("^subnet-", var.instance_connect_subnet_id))
    error_message = "instance_connect_subnet_id must be a subnet ID."
  }
}

variable "instance_connect_security_group_ids" {
  description = "Security groups for the EC2 Instance Connect endpoint"
  type        = list(string)
  default     = null

  validation {
    condition     = var.instance_connect_security_group_ids == null || alltrue([for s in coalesce(var.instance_connect_security_group_ids, []) : can(regex("^sg-", s))])
    error_message = "instance_connect_security_group_ids must be security group IDs."
  }
}

variable "instance_connect_preserve_client_ip" {
  description = "Preserve the client source IP when connecting through the Instance Connect endpoint (keeps audit trails accurate)"
  type        = bool
  default     = true
}
