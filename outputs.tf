output "id" {
  description = "Id."
  value       = azurerm_nat_gateway.this.id
}

output "name" {
  description = "Name."
  value       = azurerm_nat_gateway.this.name
}

output "public_ip_association_ids" {
  description = "Public ip association ids."
  value       = { for k, v in azurerm_nat_gateway_public_ip_association.this : k => v.id }
}

output "prefix_association_ids" {
  description = "Prefix association ids."
  value       = { for k, v in azurerm_nat_gateway_public_ip_prefix_association.this : k => v.id }
}

output "monitor_metric_alert_ids" {
  description = "Monitor metric alert ids."
  value       = { for k, v in module.monitor_metric_alert : k => v.id }
}

output "activity_alert_ids" {
  description = "Activity alert ids."
  value       = { for k, v in module.activity_alert : k => v.id }
}

output "subnet_association_ids" {
  description = "Subnet association ids."
  value       = { for key, v in azurerm_subnet_nat_gateway_association.this : key => v.id }
}
