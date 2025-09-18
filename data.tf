# Resource Groups
data "azurerm_resource_group" "rg" {
  for_each = var.resource_groups
  name     = each.value.resource_group_name
}

# Virtual Networks
data "azurerm_virtual_network" "vnet" {
  for_each            = var.vnets
  name                = each.value.vnets_name
  resource_group_name = data.azurerm_resource_group.rg[each.key].name
}

# Subnets
data "azurerm_subnet" "subnet" {
  for_each             = var.subnets
  name                 = each.value.sunet_name
  virtual_network_name = data.azurerm_virtual_network.vnet[each.key].name
  resource_group_name  = data.azurerm_resource_group.rg[each.key].name
}

# Key Vaults
data "azurerm_key_vault" "kv" {
  for_each            = var.keyvaults
  name                = each.value.key_vault_name
  resource_group_name = data.azurerm_resource_group.rg[each.key].name
}

# Secrets
data "azurerm_key_vault_secret" "username" {
  for_each     = var.vmusername
  name         = each.value.admin_name
  key_vault_id = data.azurerm_key_vault.kv[each.key].id
}

data "azurerm_key_vault_secret" "userpassword" {
  for_each     = var.vmuserpassword
  name         = each.value.admin_password_name 
  key_vault_id = data.azurerm_key_vault.kv[each.key].id
}

# Custom Images
data "azurerm_image" "custom_image" {
  for_each            = var.images
  name                = each.value.images_name
  resource_group_name = data.azurerm_resource_group.rg[each.key].name
}

# Existing Action Groups
data "azurerm_monitor_action_group" "ag" {
  for_each            = var.action_groups
  name                = each.value.action_group_name
  resource_group_name = data.azurerm_resource_group.rg[each.key].name
}
