resource "azurerm_nat_gateway" "this" {
  name                    = local.name
  resource_group_name     = var.resource_group_name
  location                = var.location
  tags                    = local.tags
  sku_name                = "Standard"
  zones                   = var.zone == null ? null : [var.zone]
  idle_timeout_in_minutes = var.idle_timeout_in_minutes
}
