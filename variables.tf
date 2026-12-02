variable "project" {
  description = "Short lowercase project name used in Azure resource names."
  type        = string
  default     = "focus"

  validation {
    condition     = can(regex("^[a-z0-9]{3,10}$", var.project))
    error_message = "project must contain 3-10 lowercase letters or numbers."
  }
}

variable "environment" {
  description = "Environment to deploy; must match the selected Terraform workspace."
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be dev or prod."
  }
}

variable "location" {
  description = "Azure region permitted by your subscription."
  type        = string
}

variable "app_service_sku" {
  description = "F1 is free; B1 is paid and supports Always On."
  type        = string
  default     = "F1"

  validation {
    condition     = contains(["F1", "B1"], var.app_service_sku)
    error_message = "This project supports F1 or B1 hosting."
  }
}

variable "log_retention_days" {
  description = "Log Analytics retention in days."
  type        = number
  default     = 30
}

variable "enable_sql" {
  description = "Create an optional Azure SQL database (billable)."
  type        = bool
  default     = false
}

variable "enable_postgres" {
  description = "Create an optional PostgreSQL database (billable)."
  type        = bool
  default     = false
}
