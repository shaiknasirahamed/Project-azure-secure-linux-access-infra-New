resource "azurerm_resource_group" "this" {
  name     = var.resource_group_name
  location = var.location
}

module "network" {
  source = "./modules/network"

  project_name        = var.project_name
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name

  vnet_address_space  = var.vnet_address_space
  subnet_app_cidr     = var.subnet_app_cidr
  subnet_bastion_cidr = var.subnet_bastion_cidr

  tags = var.tags
}
module "bastion" {
  source = "./modules/bastion"

  project_name        = var.project_name
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  subnet_bastion_id   = module.network.subnet_bastion_id
}

module "vm" {
  source = "./modules/vm"

  project_name        = var.project_name
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  subnet_app_id       = module.network.subnet_app_id
  ssh_public_key      = var.ssh_public_key
  aad_user_object_id  = var.aad_user_object_id
}
