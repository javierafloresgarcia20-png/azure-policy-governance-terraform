terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# Resource Group
resource "azurerm_resource_group" "governance" {
  name     = "rg-policy-governance-lab"
  location = var.location

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Project     = "Policy-as-Code"
  }
}

# =============================================
# Custom Policy Definitions
# =============================================

# Deny public storage accounts
resource "azurerm_policy_definition" "deny_public_storage" {
  name         = "deny-public-storage"
  policy_type  = "Custom"
  mode         = "Indexed"
  display_name = "Deny public blob storage accounts"
  description  = "Prevents creation of storage accounts with public blob access"

  policy_rule = <<POLICY
{
  "if": {
    "allOf": [
      {
        "field": "type",
        "equals": "Microsoft.Storage/storageAccounts"
      },
      {
        "field": "Microsoft.Storage/storageAccounts/allowBlobPublicAccess",
        "equals": true
      }
    ]
  },
  "then": {
    "effect": "deny"
  }
}
POLICY
}

# Require Environment tag on resources
resource "azurerm_policy_definition" "require_environment_tag" {
  name         = "require-environment-tag"
  policy_type  = "Custom"
  mode         = "Indexed"
  display_name = "Require Environment tag on all resources"
  description  = "Enforces that every resource must have an Environment tag"

  policy_rule = <<POLICY
{
  "if": {
    "not": {
      "field": "tags['Environment']",
      "exists": true
    }
  },
  "then": {
    "effect": "deny"
  }
}
POLICY
}

# =============================================
# Policy Initiative
# =============================================
resource "azurerm_policy_set_definition" "security_baseline" {
  name         = "security-baseline-initiative"
  policy_type  = "Custom"
  display_name = "Security Baseline Initiative"
  description  = "Collection of security and compliance policies for lab environment"

  policy_definition_reference {
    policy_definition_id = azurerm_policy_definition.deny_public_storage.id
  }

  policy_definition_reference {
    policy_definition_id = azurerm_policy_definition.require_environment_tag.id
  }
}

# =============================================
# Policy Assignment
# =============================================
resource "azurerm_resource_group_policy_assignment" "baseline" {
  name                 = "security-baseline-assignment"
  resource_group_id    = azurerm_resource_group.governance.id
  policy_definition_id = azurerm_policy_set_definition.security_baseline.id

  description = "Enforces security baseline policies on the lab environment"
}

# Outputs
output "resource_group_name" {
  value = azurerm_resource_group.governance.name
}

output "policy_initiative_name" {
  value = azurerm_policy_set_definition.security_baseline.name
}