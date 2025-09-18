# =========================
# Resource Groups
# =========================
variable "resource_groups" {
  description = "Resource Groups to create"
  type = map(object({
   resource_group_name     = string
    location = string
    tags     = map(string)
  }))
}

# =========================
# Virtual Networks
# =========================
variable "vnets" {
  description = "Virtual Networks to create"
  type = map(object({
    vnets_name          = string
    address_space = list(string)
    tags          = map(string)
  }))
}

# =========================
# Subnets
# =========================
variable "subnets" {
  description = "Subnets to create"
  type = map(object({
    subnet_name           = string
    address_prefixes = list(string)
  }))
}

# =========================
# NSGs
# =========================
variable "nsgs" {
  description = "Network Security Groups"
  type = map(object({
    nsg_name     = string
    location = string
    tags     = map(string)
  }))
}

# =========================
# Route Tables
# =========================
variable "routetables" {
  description = "Route Tables"
  type = map(object({
    route_name        = string
    location    = string
    next_hop_ip = string
  }))
}

# =========================
# Public IPs
# =========================
variable "public_ips" {
  description = "Public IPs"
  type = map(object({
    public_ip_name     = string
    location = string
    tags     = map(string)
  }))
}

# =========================
# VMs
# =========================
variable "vms" {
  description = "VMs"
  type = map(object({
    vm_name       = string
    nic_name      = string
    location      = string
    size          = string
    osdisk        = string
    computer_name = string
    tags          = map(string)
  }))
}

# =========================
# Recovery Vaults
# =========================
variable "recovery_vaults" {
  description = "Recovery Services Vaults"
  type = map(object({
    rsv_name              = string
    location            = string
    resource_group_name = string
    sku                 = string
    tags                = map(string)
  }))
}

# =========================
# Backup Policies
# =========================
variable "backup_policies" {
  description = "Backup Policies"
  type = map(object({
    bkp_name     = string
    timezone = string
    time     = string
    count    = number
  }))
}

# =========================
# Protected VMs
# =========================
variable "protected_vms" {
  description = "VMs to be protected"
  type = map(object({
    vm_key     = string
    vault_key  = string
    policy_key = string
  }))
}

# =========================
# Action Groups
# =========================
variable "action_groups" {
  description = "Monitor Action Groups"
  type = map(object({
    action_group_name = string
    short_name = string
    email_name = string
    email_id   = string
    tags       = map(string)
  }))
}

# =========================
# Metric Alerts
# =========================
variable "alerts" {
  description = "Metric Alerts"
  type = map(object({
    alert_name = string
    metric    = string
    operator  = string
    threshold = number
    severity  = number
    tags      = map(string)
  }))
}

# =========================
# Key Vaults & Secrets
# =========================
variable "keyvaults" {
  description = "Existing Key Vaults"
  type = map(object({
   key_vault_name = string
  }))
}

variable "vmusername" {
  description = "Secrets for VM usernames"
  type = map(object({
    admin_name = string
  }))
}

variable "vmuserpassword" {
  description = "Secrets for VM passwords"
  type = map(object({
    admin_password_name = string
  }))
}

# =========================
# Existing Custom Images
# =========================
variable "images" {
  description = "Existing Custom Images"
  type = map(object({
    images_name = string
  }))
}
