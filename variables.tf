###############################################################################
# Variables — fill values in terraform.tfvars (never commit real account IDs)
###############################################################################

variable "ct_management_account_id" {
  description = "AWS Account ID of the Control Tower management (master) account"
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.ct_management_account_id))
    error_message = "Must be a 12-digit AWS account ID."
  }
}

variable "log_archive_account_id" {
  description = "AWS Account ID of the Control Tower Log Archive account"
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.log_archive_account_id))
    error_message = "Must be a 12-digit AWS account ID."
  }
}

variable "audit_account_id" {
  description = "AWS Account ID of the Control Tower Audit account"
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.audit_account_id))
    error_message = "Must be a 12-digit AWS account ID."
  }
}

variable "aft_management_account_id" {
  description = "AWS Account ID of the dedicated AFT management account (separate from CT management)"
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.aft_management_account_id))
    error_message = "Must be a 12-digit AWS account ID."
  }
}

variable "ct_home_region" {
  description = "Primary AWS region where Control Tower is deployed"
  type        = string
  default     = "us-east-1"
}

variable "tf_backend_secondary_region" {
  description = "Secondary region for AFT Terraform state replication"
  type        = string
  default     = "us-west-2"
}
