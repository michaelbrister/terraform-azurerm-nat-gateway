variables {
  workload            = "orders"
  environment         = "dev"
  resource_group_name = "rg-orders"
  location            = "eastus"
  public_ip_ids       = { primary = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/publicIPAddresses/pip-orders-dev" }
}
run "naming" {
  command = plan
  assert {
    condition     = local.name == "${local.caf_prefix}-orders-dev"
    error_message = "Check generated name."
  }
}
run "invalid_public_ip_ids" {
  command = plan
  variables { public_ip_ids = {} }
  expect_failures = [var.public_ip_ids]
}
run "invalid_zone" {
  command = plan
  variables { zone = "4" }
  expect_failures = [var.zone]
}
run "invalid_idle_timeout_in_minutes" {
  command = plan
  variables { idle_timeout_in_minutes = 3 }
  expect_failures = [var.idle_timeout_in_minutes]
}
