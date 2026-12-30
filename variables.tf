variable "workload" {
  description = "Short workload or application name used in CAF naming (ng-<workload>-<environment>[-<location_short>][-<instance>])."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$", lower(var.workload))) && !strcontains(var.workload, "--")
    error_message = "workload must contain only alphanumeric characters and single hyphens, and cannot start or end with a hyphen."
  }
}

variable "environment" {
  description = "Environment identifier used in CAF naming and default tags (e.g., dev, test, stg, prod)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$", lower(var.environment))) && !strcontains(var.environment, "--")
    error_message = "environment must contain only alphanumeric characters and single hyphens, and cannot start or end with a hyphen."
  }
}

variable "location_short" {
  description = "Optional short Azure region code for CAF naming (e.g., eus, eus2, wus2, weu, neu, uks, cac). Omit to keep names shorter."
  type        = string
  default     = null

  validation {
    condition     = var.location_short == null ? true : can(regex("^[a-z0-9]{2,8}$", lower(var.location_short)))
    error_message = "location_short must be 2 to 8 alphanumeric characters (e.g., eus, eus2, weu)."
  }
}

variable "instance" {
  description = "Optional instance suffix for CAF naming when deploying multiple instances (e.g., 001, 01)."
  type        = string
  default     = null

  validation {
    condition     = var.instance == null ? true : can(regex("^[a-z0-9]{1,6}$", lower(var.instance)))
    error_message = "instance must be 1 to 6 alphanumeric characters (e.g., 001)."
  }
}

variable "name_override" {
  description = "Explicit resource name. Retain the ng- prefix."
  type        = string
  default     = null
  validation {
    condition     = length(var.name_override == null ? local.generated_name : var.name_override) <= 60 && can(regex("^ng-[a-z0-9]+(-[a-z0-9]+)*$", var.name_override == null ? local.generated_name : lower(var.name_override)))
    error_message = "Use a ng- name of at most 60 characters with alphanumeric segments and single hyphens."
  }
}

variable "resource_group_name" {
  description = "Existing resource group that owns the resource."
  type        = string
  nullable    = false
}

variable "location" {
  description = "Azure region for the resource."
  type        = string
  nullable    = false
}

variable "enable_default_tags" {
  description = "When true, merges default CAF-aligned tags (Environment, Workload, ManagedBy) with var.tags."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Map of resource tags to apply to the resources. Overrides default tags on matching keys."
  type        = map(string)
  default     = {}
}

variable "monitoring" {
  description = "Optional metric rules scoped to this resource. Per-rule action groups override the shared list."
  type = object({
    activity_alerts = optional(map(object({
      enabled          = optional(bool, true)
      operation_name   = string
      status           = optional(string)
      action_group_ids = optional(list(string))
    })), {})
    enabled          = optional(bool, true)
    instance         = optional(string)
    action_group_ids = optional(list(string), [])
    alerts = optional(map(object({
      metric_name    = string
      aggregation    = optional(string, "Average")
      operator       = optional(string, "GreaterThanOrEqual")
      threshold      = optional(number)
      severity_alias = optional(string)
      dynamic_threshold = optional(object({
        alert_sensitivity        = optional(string, "Medium")
        evaluation_total_count   = optional(number, 4)
        evaluation_failure_count = optional(number, 4)
        ignore_data_before       = optional(string)
      }))
      severity           = optional(number, 2)
      enabled            = optional(bool, true)
      description        = optional(string)
      frequency          = optional(string, "PT1M")
      window_size        = optional(string, "PT5M")
      runbook_url        = optional(string)
      webhook_properties = optional(map(string), {})
      dimensions         = optional(map(object({ operator = optional(string, "Include"), values = list(string) })), {})
      action_group_ids   = optional(list(string))
    })), {})
  })
  default  = {}
  nullable = false
  validation {
    condition     = alltrue([for alert in values(var.monitoring.alerts) : (alert.threshold == null) != (alert.dynamic_threshold == null)])
    error_message = "Each alert requires either threshold or dynamic_threshold."
  }
}

variable "idle_timeout_in_minutes" {
  description = "TCP idle timeout in minutes."
  type        = number
  default     = 4
  nullable    = false
  validation {
    condition     = floor(var.idle_timeout_in_minutes) == var.idle_timeout_in_minutes && var.idle_timeout_in_minutes >= 4 && var.idle_timeout_in_minutes <= 120
    error_message = "Use a whole number of minutes between 4 and 120."
  }
}

variable "subnet_ids" {
  description = "Subnets associated with this resource. Use stable keys even when the IDs are not yet known."
  type        = map(string)
  default     = {}
  nullable    = false
  validation {
    condition     = length(distinct([for id in values(var.subnet_ids) : lower(id)])) == length(var.subnet_ids) && alltrue([for id in values(var.subnet_ids) : can(regex("(?i)^/subscriptions/[^/]+/resourceGroups/[^/]+/providers/Microsoft[.]Network/virtualNetworks/[^/]+/subnets/[^/]+$", id))])
    error_message = "Supply unique Azure resource IDs for subnet_ids."
  }
}

variable "zone" {
  description = "Optional single zone for Standard NAT Gateway."
  type        = string
  default     = null
  validation {
    condition     = var.zone == null ? true : contains(["1", "2", "3"], var.zone)
    error_message = "Use zone 1, 2 or 3."
  }
}

variable "public_ip_ids" {
  validation {
    condition     = length(var.public_ip_ids) + length(var.public_ip_prefix_ids) > 0 && length(var.public_ip_ids) + length(var.public_ip_prefix_ids) <= 16
    error_message = "Specify at least one outbound IP or prefix and at most 16 associations."
  }
  description = "Public IP addresses. Use stable keys even when the IDs are not yet known."
  type        = map(string)
  default     = {}
  nullable    = false
  validation {
    condition     = length(distinct([for id in values(var.public_ip_ids) : lower(id)])) == length(var.public_ip_ids) && alltrue([for id in values(var.public_ip_ids) : can(regex("(?i)^/subscriptions/[^/]+/resourceGroups/[^/]+/providers/Microsoft[.]Network/publicIPAddresses/[^/]+$", id))])
    error_message = "Supply unique Azure resource IDs for public_ip_ids."
  }
}

variable "public_ip_prefix_ids" {
  description = "Public IP prefixes. Use stable keys even when the IDs are not yet known."
  type        = map(string)
  default     = {}
  nullable    = false
  validation {
    condition     = length(distinct([for id in values(var.public_ip_prefix_ids) : lower(id)])) == length(var.public_ip_prefix_ids) && alltrue([for id in values(var.public_ip_prefix_ids) : can(regex("(?i)^/subscriptions/[^/]+/resourceGroups/[^/]+/providers/Microsoft[.]Network/publicIPPrefixes/[^/]+$", id))])
    error_message = "Supply unique Azure resource IDs for public_ip_prefix_ids."
  }
}
