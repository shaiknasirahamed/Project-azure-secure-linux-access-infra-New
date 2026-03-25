resource "azurerm_public_ip" "this" {
  name                = "${var.project_name}-bastion-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"
  allocation_method   = "Static"
}

resource "azurerm_bastion_host" "this" {
  name                = "${var.project_name}-bastion"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                 = "bastion-ipconfig"
    subnet_id            = var.subnet_bastion_id
    public_ip_address_id = azurerm_public_ip.this.id
  }
}
