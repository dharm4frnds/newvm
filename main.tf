# Resource Groups
resource "azurerm_resource_group" "rg" {
  for_each = var.resource_groups
  name     = each.value.resource_group_name
  location = each.value.location
  tags     = each.value.tags
}

# VNets
resource "azurerm_virtual_network" "vnet" {
  for_each            = var.vnets
  name                = each.value.vnets_name
  address_space       = each.value.address_space
  location            = azurerm_resource_group.rg[each.key].location
  resource_group_name = azurerm_resource_group.rg[each.key].name
  tags                = each.value.tags
}

# Subnets
resource "azurerm_subnet" "subnet" {
  for_each             = var.subnets
  name                 = each.value.subnet_name
  address_prefixes     = each.value.address_prefixes
  virtual_network_name = azurerm_virtual_network.vnet[each.key].name
  resource_group_name  = azurerm_resource_group.rg[each.key].name
}

# NSGs
resource "azurerm_network_security_group" "nsg" {
  for_each            = var.nsgs
  name                = each.value.nsg_name
  location            = each.value.location
  resource_group_name = azurerm_resource_group.rg[each.key].name
  tags                = each.value.tags
}

# NSG Association
resource "azurerm_subnet_network_security_group_association" "nsg_assoc" {
  for_each = var.subnets
  subnet_id                 = azurerm_subnet.subnet[each.key].id
  network_security_group_id = azurerm_network_security_group.nsg[each.key].id
}

# Route Tables
resource "azurerm_route_table" "rt" {
  for_each            = var.routetables
  name                = each.value.route_name
  location            = each.value.location
  resource_group_name = azurerm_resource_group.rg[each.key].name

  route {
    name                   = "default"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = each.value.next_hop_ip
  }
}

# Route Table Association
resource "azurerm_subnet_route_table_association" "rt_assoc" {
  for_each        = var.subnets
  subnet_id       = azurerm_subnet.subnet[each.key].id
  route_table_id  = azurerm_route_table.rt[each.key].id
}

# Public IPs
resource "azurerm_public_ip" "pip" {
  for_each            = var.public_ips
  name                = each.value.public_ip_name
  location            = each.value.location
  resource_group_name = azurerm_resource_group.rg[each.key].name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = each.value.tags
}

# Network Interfaces
resource "azurerm_network_interface" "nic" {
  for_each            = var.vms
  name                = each.value.nic_name
  location            = each.value.location
  resource_group_name = azurerm_resource_group.rg[each.key].name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet[each.key].id
    private_ip_address_allocation = "Static"
    public_ip_address_id          = azurerm_public_ip.pip[each.key].id
  }
}

# Linux Virtual Machines
resource "azurerm_linux_virtual_machine" "vm" {
  for_each            = var.vms
  name                = each.value.vm_name
  location            = each.value.location
  resource_group_name = azurerm_resource_group.rg[each.key].name
  size                = each.value.size

  admin_username = data.azurerm_key_vault_secret.username[each.key].value
  admin_password = data.azurerm_key_vault_secret.userpassword[each.key].value

  network_interface_ids = [azurerm_network_interface.nic[each.key].id]

  source_image_id = data.azurerm_image.custom_image[each.key].id

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    name                 = each.value.osdisk
  }

  computer_name                   = each.value.computer_name
  disable_password_authentication = false
  tags                             = each.value.tags
}

# Recovery Vaults
resource "azurerm_recovery_services_vault" "rsv" {
  for_each            = var.recovery_vaults
  name                = each.value.rsv_name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  sku                 = each.value.sku
  soft_delete_enabled = true
  tags                = each.value.tags
}

# Backup Policies
resource "azurerm_backup_policy_vm" "policy" {
  for_each            = var.backup_policies
  name                = each.value.bkp_name
  resource_group_name = azurerm_recovery_services_vault.rsv["dev"].resource_group_name
  recovery_vault_name = azurerm_recovery_services_vault.rsv["dev"].name

  timezone = each.value.timezone

  backup {
    frequency = "Daily"
    time      = each.value.time
  }

  retention_daily {
    count = each.value.count
  }
}

# Protected VMs
resource "azurerm_backup_protected_vm" "protected" {
  for_each            = var.protected_vms
  resource_group_name = azurerm_resource_group.rg[each.key].name
  recovery_vault_name = azurerm_recovery_services_vault.rsv[each.key].name
  source_vm_id        = azurerm_linux_virtual_machine.vm[each.key].id
  backup_policy_id    = azurerm_backup_policy_vm.policy[each.key].id
}

# Action Groups
resource "azurerm_monitor_action_group" "ag" {
  for_each            = var.action_groups
  name                = each.value.action_group_name
  resource_group_name = azurerm_resource_group.rg[each.key].name
  short_name          = each.value.short_name
  tags                = each.value.tags

  email_receiver {
    name          = each.value.email_name
    email_address = each.value.email_id
  }
}

# Metric Alerts
resource "azurerm_monitor_metric_alert" "alerts" {
  for_each            = var.alerts
  name                = each.value.alert_name
  resource_group_name = azurerm_resource_group.rg[each.key].name
  scopes              = [azurerm_linux_virtual_machine.vm[each.key].id]
  severity            = each.value.severity
  frequency           = "PT5M"
  window_size         = "PT5M"
  tags                = each.value.tags

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = each.value.metric
    aggregation      = "Average"
    operator         = each.value.operator
    threshold        = each.value.threshold
  }

  action {
    action_group_id = azurerm_monitor_action_group.ag[each.key].id
  }
}
