resource "azurerm_nat_gateway_public_ip_association" "this" {
  for_each             = var.public_ip_ids
  nat_gateway_id       = azurerm_nat_gateway.this.id
  public_ip_address_id = each.value
}

resource "azurerm_nat_gateway_public_ip_prefix_association" "this" {
  for_each            = var.public_ip_prefix_ids
  nat_gateway_id      = azurerm_nat_gateway.this.id
  public_ip_prefix_id = each.value
}
