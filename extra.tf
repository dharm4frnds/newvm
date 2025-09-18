# Recovery Services Vault
resource "azurerm_recovery_services_vault" "rsv" {
  name                = "AZ-CI-RSV-TENSAI-DEV-01"
  location            = "Central India"
  resource_group_name = "AZ-CI-RG-TENSAI-DEV-01"
  sku                 = "Standard"
  soft_delete_enabled = true
}

resource "azurerm_backup_policy_vm" "example" {
  name                = "tfex-recovery-vault-policy"
  resource_group_name = azurerm_resource_group.example.name
  recovery_vault_name = azurerm_recovery_services_vault.example.name

  timezone = "UTC"

  backup {
    frequency = "Daily"
    time      = "23:30"
  }

  retention_daily {
    count = 07
  }
}

# 2. Associate Snapshot with Policy via Backup
resource "azurerm_backup_protected_vm" "example" {
  resource_group_name = "<your-rg>"
  recovery_vault_name = azurerm_recovery_services_vault.rsv.name
  source_vm_id        = "<your-vm-or-snapshot-id>"
  backup_policy_id    = azurerm_backup_policy_vm.example.id
}

resource "azurerm_monitor_action_group" "ag" {
  name                = "ag-php83-webapp"
  resource_group_name = azurerm_resource_group.rg.name
  short_name          = "phpag"

  # Email receiver
  email_receiver {
    name          = "team-email"
    email_address = "team@example.com"
  }
}
# CPU > 80% (Warning)
resource "azurerm_monitor_metric_alert" "cpu_warning" {
  name                = "AZ-CI-CPUAlert-80"
  resource_group_name = azurerm_resource_group.rg.name
  scopes              = [azurerm_linux_virtual_machine.vm.id] # ya VM ID
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.ag.id
  }
}

# CPU > 90% (Error)
resource "azurerm_monitor_metric_alert" "cpu_error" {
  name                = "AZ-CI-CPUAlert-90"
  resource_group_name = azurerm_resource_group.rg.name
  scopes              = [azurerm_linux_virtual_machine.vm.id]
  severity            = 1
  frequency           = "PT5M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 90
  }

  action {
    action_group_id = azurerm_monitor_action_group.ag.id
  }
}

# CPU > 95% (Critical)
resource "azurerm_monitor_metric_alert" "cpu_critical" {
  name                = "AZ-CI-CPUAlert-95"
  resource_group_name = azurerm_resource_group.rg.name
  scopes              = [azurerm_linux_virtual_machine.vm.id]
  severity            = 0
  frequency           = "PT5M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 95
  }

  action {
    action_group_id = azurerm_monitor_action_group.ag.id
  }
}
# Memory < 1000000000 Bytes (Error)
resource "azurerm_monitor_metric_alert" "memory_error" {
  name                = "AZ-CI-MemoryAlert-1GB"
  resource_group_name = azurerm_resource_group.rg.name
  scopes              = [azurerm_linux_virtual_machine.vm.id]
  severity            = 1
  frequency           = "PT5M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Available Memory Bytes"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 1000000000
  }

  action {
    action_group_id = azurerm_monitor_action_group.ag.id
  }
}

# Memory < 2000000000 Bytes (Warning)
resource "azurerm_monitor_metric_alert" "memory_warning" {
  name                = "AZ-CI-MemoryAlert-2GB"
  resource_group_name = azurerm_resource_group.rg.name
  scopes              = [azurerm_linux_virtual_machine.vm.id]
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Available Memory Bytes"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 2000000000
  }

  action {
    action_group_id = azurerm_monitor_action_group.ag.id
  }
}
