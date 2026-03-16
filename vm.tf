########## Jump Box VM
##########

resource "azurerm_network_interface" "vm_nic" {
  count               = var.vmdeploy ? 1 : 0
  name                = "${var.prefix}-nic-winvm-${random_string.random.result}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "ipconfig"
    subnet_id                     = azurerm_subnet.vm_subnet.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_windows_virtual_machine" "winvm" {
  count                 = var.vmdeploy ? 1 : 0
  name                  = "${var.prefix}-winvm1"
  computer_name         = "jumpbox1"
  resource_group_name   = azurerm_resource_group.rg.name
  location              = azurerm_resource_group.rg.location
  size                  = "Standard_B4ms"
  admin_username        = var.admin_username
  admin_password        = local.admin_password
  license_type          = "Windows_Server"
  network_interface_ids = [azurerm_network_interface.vm_nic[0].id]

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-datacenter-azure-edition"
    version   = "latest"
  }

  os_disk {
    storage_account_type = "Standard_LRS"
    caching              = "ReadWrite"
  }

  boot_diagnostics {
    storage_account_uri = ""
  }
}
