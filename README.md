# Azure Policy as Code - Governance Lab

This repository demonstrates **Policy as Code** using Terraform to enforce security and compliance guardrails in Azure.

## What This Lab Does
- Creates custom Azure Policies
- Groups policies into an Initiative
- Assigns policies at Resource Group level
- Enforces tagging and security best practices

## Policies Included
- Deny public blob storage accounts
- Require Environment tag on all resources

## Technologies Used
- Terraform ≥ 1.5
- Azure Policy
- Azure Resource Manager

## How to Deploy

```bash
terraform init
terraform plan
terraform apply
