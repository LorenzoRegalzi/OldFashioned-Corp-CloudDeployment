# ──────────────────────────────────────────────────────────────
# OldFashioned Corp. – Azure Landing Zone
# Outputs
# ──────────────────────────────────────────────────────────────

output "resource_group_name" {
  description = "Name of the Resource Group"
  value       = azurerm_resource_group.rg.name
}

output "vnet_id" {
  description = "ID of the Virtual Network"
  value       = azurerm_virtual_network.vnet.id
}

output "subnet_id" {
  description = "ID of the application subnet"
  value       = azurerm_subnet.app_subnet.id
}

output "web_app_url" {
  description = "Default URL of the deployed Web App"
  value       = "https://${azurerm_windows_web_app.web_app.default_hostname}"
}

output "web_app_name" {
  description = "Name of the Web App (useful for CI/CD pipelines)"
  value       = azurerm_windows_web_app.web_app.name
}

output "log_analytics_workspace_id" {
  description = "ID of the Log Analytics Workspace for monitoring configuration"
  value       = azurerm_log_analytics_workspace.logs.id
}
