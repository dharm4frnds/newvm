resource_groups = {
  rg1 = {
    resource_group_name     = "rg-dev"
    location = "eastus"
    tags     = { 
    env = "dev" 
    }
  }
}

vnets = {
  vnet1 = {
    vnets_name          = "dev-vnet"
    address_space = ["10.0.0.0/16"]
    tags          = {
         env = "dev"
          }
  }
}

subnets = {
  subnet1 = {
    subnet_name            = "dev-subnet"
    address_prefixes = ["10.0.1.0/24"]
  }
}

nsgs = {
 nsg1 = {
    nsg_name    = "dev-nsg"
    location = "eastus"
    tags     = { 
        env = "dev"
         }
  }
}

routetables = {
  rt1 = {
    route_name       = "dev-rt"
    location    = "eastus"
    next_hop_ip = "10.0.1.4"
    
  }
}

public_ips = {
  pip1 = {
    public_ip_name     = "dev-pip"
    location = "eastus"
    tags     = { 
        env = "dev" 
    }
  }
}

vms = {
  vm1 = {
    vm_name       = "dev-vm"
    nic_name      = "dev-nic"
    location      = "eastus"
    size          = "Standard_B2s"
    osdisk        = "dev-osdisk"
    computer_name = "devvm"
    tags          = { 
        env = "dev"
         }
  }
}

keyvaults = {
  kv1 = { 
    key_vault_name= "dev-kv"
 }
}

vmusername = {
  vmuser1 = { 
    admin_name = "vmuser" 
    }
}

vmuserpassword = {
  vmpass1 = { 
    admin_password_name = "vmpass" 
    }
}

images = {
  image1 = { 
    images_name= "custom-image" 
    }
}

recovery_vaults = {
  rsv1 = {
    rsv_name               = "dev-rsv"
    location            = "eastus"
    resource_group_name = "rg-dev"
    sku                 = "Standard"
    tags                = { 
        env = "dev"
         }
  }
}

backup_policies = {
  policy1 = {
    bkp_name      = "dev-policy"
    timezone = "India Standard Time"
    time     = "23:00"
    count    = 7
  }
}

protected_vms = {
  protected1 = {
    vm_key     = "devvm"
    vault_key  = "dev"
    policy_key = "devpolicy"
  }
}

action_groups = {
  ag1 = {
    action_group_name = "AZI-CI-ACTIONGROUP"
    short_name = "devag"
    email_name = "Admin"
    email_id   = "admin@example.com"
    tags       = {
         env = "dev"
          }
  }
}

alerts = {
  cpu_warning = {
    metric    = "Percentage CPU"
    operator  = "GreaterThan"
    threshold = 80
    severity  = 2
    tags      = { 
        env = "dev"
         }
  }

  cpu_error = {
    metric    = "Percentage CPU"
    operator  = "GreaterThan"
    threshold = 90
    severity  = 1
    tags      = { 
        env = "dev"
         }
  }

  cpu_critical = {
    metric    = "Percentage CPU"
    operator  = "GreaterThan"
    threshold = 95
    severity  = 0
    tags      = {
        env = "dev" 
        }
  }

  memory_warning = {
    metric    = "Available Memory Bytes"
    operator  = "LessThan"
    threshold = 2000000000
    severity  = 2
    tags      = { 
        env = "dev" 
        }
  }

  memory_error = {
    metric    = "Available Memory Bytes"
    operator  = "LessThan"
    threshold = 1000000000
    severity  = 1
    tags      = { 
        env = "dev" 
        }
  }
}

