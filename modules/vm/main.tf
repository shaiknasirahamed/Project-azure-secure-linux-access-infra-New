resource "azurerm_network_interface" "this" {
  name                = "${var.project_name}-vm-nic"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_app_id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "this" {
  name                = "${var.project_name}-vm"
  location            = var.location
  resource_group_name = var.resource_group_name
  size                = "Standard_DC2s_v3"
  admin_username      = "azureuser"

  network_interface_ids = [
    azurerm_network_interface.this.id
  ]

  admin_ssh_key {
    username   = "azureuser"
    public_key = file(var.ssh_public_key)
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  disable_password_authentication = true

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
}
#resource "azurerm_virtual_machine_extension" "aad_login" {
 # name               = "AADLoginForLinux"
  #virtual_machine_id = azurerm_linux_virtual_machine.this.id
  #publisher          = "Microsoft.Azure.ActiveDirectory"
  #type               = "AADLoginForLinux"
  #type_handler_version = "1.0"
  #auto_upgrade_minor_version = true
#}

resource "azurerm_role_assignment" "vm_login" {
  scope                = azurerm_linux_virtual_machine.this.id
  role_definition_name = "Virtual Machine Administrator Login"
  principal_id         = var.aad_user_object_id
}
