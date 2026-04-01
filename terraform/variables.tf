# ──────────────────────────────────────────────────────────────
# OldFashioned Corp. – Azure Landing Zone
# Input Variables
# ──────────────────────────────────────────────────────────────

variable "project_name" {
  description = "Base name used for every resource (e.g. OldFashioned)"
  type        = string
  default     = "OldFashioned"
}

variable "location" {
  description = "Primary Azure region – West Europe chosen for data-residency compliance"
  type        = string
  default     = "westeurope"
}

variable "vnet_address_space" {
  description = "Address space for the Virtual Network (CIDR)"
  type        = string
  default     = "10.10.0.0/16"
}

variable "subnet_address_prefix" {
  description = "Address prefix for the application subnet"
  type        = string
  default     = "10.10.1.0/24"
}

variable "app_service_sku" {
  description = "SKU for the App Service Plan (S1 supports auto-scale and VNet integration)"
  type        = string
  default     = "S1"
}

variable "tags" {
  description = "Default tags applied to every resource for governance and cost tracking"
  type        = map(string)
  default = {
    Project     = "CloudMigration"
    Environment = "Production"
    Owner       = "Jeremy-CTO"
    ManagedBy   = "Terraform"
  }
}
