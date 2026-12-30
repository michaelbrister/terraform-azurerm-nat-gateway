provider "azurerm" {
  features {}
}

module "example" {
  source              = "../.."
  workload            = "orders"
  environment         = "dev"
  resource_group_name = "rg-orders"
  location            = "eastus"
  public_ip_ids       = { primary = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/publicIPAddresses/pip-orders-dev" }
}
