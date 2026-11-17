variable "common_tags" {
  description = "This is to help you add tags to your cloud objects"
  type        = map(any)

  validation {
    condition     = length(var.common_tags) <= 50
    error_message = "common_tags can hold at most 50 tags (the AWS per-resource limit)."
  }
}

variable "name" {
  description = "Name of the example Client VPN"
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{0,40}$", var.name))
    error_message = "name must start with a letter and contain only letters, digits and hyphens."
  }
}

variable "vpc_id" {
  description = "VPC to attach the Client VPN to"
  type        = string

  validation {
    condition     = can(regex("^vpc-", var.vpc_id))
    error_message = "vpc_id must start with vpc-."
  }
}

variable "server_certificate_domain" {
  description = "Domain of the issued ACM server certificate"
  type        = string

  validation {
    condition     = length(var.server_certificate_domain) > 0
    error_message = "server_certificate_domain must not be empty."
  }
}

variable "client_root_certificate_domain" {
  description = "Domain of the ACM client root certificate chain used for mutual auth"
  type        = string

  validation {
    condition     = length(var.client_root_certificate_domain) > 0
    error_message = "client_root_certificate_domain must not be empty."
  }
}

variable "engineering_group_id" {
  description = "Directory/IdP group ID allowed to reach the VPC"
  type        = string

  validation {
    condition     = length(var.engineering_group_id) > 0
    error_message = "engineering_group_id must not be empty."
  }
}

variable "shared_services_cidr" {
  description = "Peered shared services CIDR routed through the VPN"
  type        = string

  validation {
    condition     = can(cidrhost(var.shared_services_cidr, 0))
    error_message = "shared_services_cidr must be a valid CIDR."
  }
}
