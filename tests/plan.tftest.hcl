mock_provider "azurerm" {}
variables {
  workload            = "orders"
  environment         = "dev"
  resource_group_name = "rg-orders"
  location            = "eastus"
  public_ip_ids       = { primary = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/publicIPAddresses/pip-orders-dev" }
}
run "defaults" {
  command = plan
  assert {
    condition     = length(output.public_ip_association_ids) == 1 && azurerm_nat_gateway.this.idle_timeout_in_minutes == 4
    error_message = "Unexpected defaults configuration."
  }
}
run "complete" {
  command = plan
  variables {
    subnet_ids           = { workloads = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/virtualNetworks/vnet-orders/subnets/workloads" }
    zone                 = "1"
    public_ip_prefix_ids = { pool = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/publicIPPrefixes/orders" }
    monitoring           = { alerts = { dropped-packets = { metric_name = "PacketDropCount", aggregation = "Total", threshold = 10, operator = "GreaterThan" } } }
  }
  assert {
    condition     = length(output.prefix_association_ids) == 1 && length(output.subnet_association_ids) == 1 && length(output.monitor_metric_alert_ids) == 1
    error_message = "Unexpected complete configuration."
  }
}
