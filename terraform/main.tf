# ──────────────────────────────────────────────────────────────
# OldFashioned Corp. – Azure Landing Zone
# Main Infrastructure Definition
# ──────────────────────────────────────────────────────────────
#
# This configuration deploys a foundational Azure Landing Zone
# to replace the company's fragile on-premises infrastructure.
# It provisions 7 resources that form the basis for a secure,
# scalable, and observable cloud environment.
# ──────────────────────────────────────────────────────────────

# ─── 1. RESOURCE GROUP ──────────────────────────────────────
# Logical container for all resources – enables lifecycle
# management and RBAC scoping at the group level.
resource "azurerm_resource_group" "rg" {
  name     = "${var.project_name}-RG"
  location = var.location
  tags     = var.tags
}

# ─── 2. VIRTUAL NETWORK (VNet) ──────────────────────────────
# Provides network isolation. All workloads communicate over
# private IPs, replacing the flat, unprotected on-premises LAN.
resource "azurerm_virtual_network" "vnet" {
  name                = "${var.project_name}-VNet"
  address_space       = [var.vnet_address_space]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = var.tags
}

# ─── 3. SUBNET ──────────────────────────────────────────────
# Dedicated subnet for the application tier. Delegation to
# Microsoft.Web enables VNet Integration for the App Service,
# so the web app can access private resources without exposure.
resource "azurerm_subnet" "app_subnet" {
  name                 = "${var.project_name}-AppSubnet"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.subnet_address_prefix]

  delegation {
    name = "webapp-delegation"
    service_delegation {
      name = "Microsoft.Web/serverFarms"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/action"
      ]
    }
  }
}

# ─── 4. NETWORK SECURITY GROUP (NSG) ────────────────────────
# Firewall rules at the subnet level. Allows only HTTPS
# inbound – a massive improvement over the current setup
# where the server room has zero technical safeguards.
resource "azurerm_network_security_group" "nsg" {
  name                = "${var.project_name}-NSG"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = var.tags

  security_rule {
    name                       = "AllowHTTPS"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "DenyAllInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# Associate the NSG with the application subnet
resource "azurerm_subnet_network_security_group_association" "nsg_assoc" {
  subnet_id                 = azurerm_subnet.app_subnet.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

# ─── 5. APP SERVICE PLAN ────────────────────────────────────
# PaaS compute layer. The S1 SKU supports auto-scaling and
# VNet integration. Choosing PaaS over IaaS (VMs) removes
# OS-level patching from the IT team's workload, directly
# addressing their burnout from "unnecessary emergencies."
resource "azurerm_service_plan" "app_plan" {
  name                = "${var.project_name}-AppPlan"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  os_type             = "Windows"
  sku_name            = var.app_service_sku
  tags                = var.tags
}

# ─── 6. APP SERVICE (Web App) ───────────────────────────────
# Hosts the legacy .NET monolith. App Service provides
# self-healing, built-in TLS, deployment slots, and
# continuous deployment – replacing USB-stick releases.
resource "azurerm_windows_web_app" "web_app" {
  name                = "${var.project_name}-WebApp-${random_string.suffix.result}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  service_plan_id     = azurerm_service_plan.app_plan.id
  tags                = var.tags

  site_config {
    always_on        = true
    ftps_state       = "Disabled"
    minimum_tls_version = "1.2"

    application_stack {
      dotnet_version = "v8.0"
    }
  }

  # Enforce HTTPS – no unencrypted traffic
  https_only = true
}

# ─── 7. LOG ANALYTICS WORKSPACE ─────────────────────────────
# Central observability hub. All logs and metrics flow here,
# solving the "no observability or alerting" pain point.
# Enables KQL queries, dashboards, and automated alerts.
resource "azurerm_log_analytics_workspace" "logs" {
  name                = "${var.project_name}-LogAnalytics"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "PerGB2018"
  retention_in_days   = 90
  tags                = var.tags
}

# ─── HELPERS ─────────────────────────────────────────────────
# Random suffix to guarantee globally unique App Service name
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}
