variable "postgresql_flexible_servers" {
  description = <<EOT
Map of postgresql_flexible_servers, attributes below
Required:
    - location
    - name
    - resource_group_name
Optional:
    - administrator_login
    - administrator_password
    - administrator_password_key_vault_id (with administrator_password_key_vault_secret_name, reads administrator_password from Key Vault instead)
    - administrator_password_key_vault_secret_name (with administrator_password_key_vault_id, reads administrator_password from Key Vault instead)
    - administrator_password_wo
    - administrator_password_wo_version
    - auto_grow_enabled
    - backup_retention_days
    - create_mode
    - delegated_subnet_id
    - geo_redundant_backup_enabled
    - point_in_time_restore_time_in_utc
    - private_dns_zone_id
    - public_network_access_enabled
    - replication_role
    - sku_name
    - source_server_id
    - storage_iops
    - storage_mb
    - storage_throughput
    - storage_tier
    - storage_type
    - tags
    - version
    - zone
    - authentication (block):
        - active_directory_auth_enabled (optional)
        - password_auth_enabled (optional)
        - tenant_id (optional)
    - cluster (block):
        - default_database_name (optional)
        - size (required)
    - customer_managed_key (block):
        - geo_backup_key_vault_key_id (optional)
        - geo_backup_user_assigned_identity_id (optional)
        - key_vault_key_id (required)
        - primary_user_assigned_identity_id (optional)
    - high_availability (block):
        - mode (required)
        - standby_availability_zone (optional)
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - maintenance_window (block):
        - day_of_week (optional)
        - start_hour (optional)
        - start_minute (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                                     = string
    name                                         = string
    resource_group_name                          = string
    administrator_login                          = optional(string)
    administrator_password                       = optional(string)
    administrator_password_key_vault_id          = optional(string)
    administrator_password_key_vault_secret_name = optional(string)
    administrator_password_wo                    = optional(string)
    administrator_password_wo_version            = optional(number)
    auto_grow_enabled                            = optional(bool)
    backup_retention_days                        = optional(number)
    create_mode                                  = optional(string)
    delegated_subnet_id                          = optional(string)
    geo_redundant_backup_enabled                 = optional(bool)
    point_in_time_restore_time_in_utc            = optional(string)
    private_dns_zone_id                          = optional(string)
    public_network_access_enabled                = optional(bool)
    replication_role                             = optional(string)
    sku_name                                     = optional(string)
    source_server_id                             = optional(string)
    storage_iops                                 = optional(number)
    storage_mb                                   = optional(number)
    storage_throughput                           = optional(number)
    storage_tier                                 = optional(string)
    storage_type                                 = optional(string)
    tags                                         = optional(map(string))
    version                                      = optional(string)
    zone                                         = optional(string)
    authentication = optional(object({
      active_directory_auth_enabled = optional(bool)
      password_auth_enabled         = optional(bool)
      tenant_id                     = optional(string)
    }))
    cluster = optional(object({
      default_database_name = optional(string)
      size                  = number
    }))
    customer_managed_key = optional(object({
      geo_backup_key_vault_key_id          = optional(string)
      geo_backup_user_assigned_identity_id = optional(string)
      key_vault_key_id                     = string
      primary_user_assigned_identity_id    = optional(string)
    }))
    high_availability = optional(object({
      mode                      = string
      standby_availability_zone = optional(string)
    }))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    maintenance_window = optional(object({
      day_of_week  = optional(number)
      start_hour   = optional(number)
      start_minute = optional(number)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        (v.administrator_password_key_vault_id == null) == (v.administrator_password_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both administrator_password_key_vault_id and administrator_password_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        (length(v.name) >= 1 && length(v.name) <= 63) && (can(regex("^[a-z0-9]([a-z0-9-]+[a-z0-9])?$", v.name)))
      )
    ])
    error_message = "all of: must be between 1 and 63 characters; must only contains numbers, lowercase characters and '-'"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.administrator_login == null || ((length(trimspace(v.administrator_login)) > 0))
      )
    ])
    error_message = "all of: must not be empty or only whitespace (1 further check(s) enforced by the provider, not mirrored here)"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.administrator_password == null || (length(v.administrator_password) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.administrator_password_wo == null || (length(v.administrator_password_wo) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.authentication == null || (v.authentication.tenant_id == null || (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", v.authentication.tenant_id))))
      )
    ])
    error_message = "must be a valid UUID"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.sku_name == null || (can(regex("^((B_Standard_B((1|2|4|8|12|16|20)ms|2s))|(GP_Standard_D(((2|4|8|16|32|48|64)s_v3)|((2|4|8|16|32|48|64)ds_v4)|((2|4|8|16|32|48|64|96)ds_v5)|((2|4|8|16|32|48|64|96)ds_v6)|((2|4|8|16|32|48|64|96)ads_v5)|(C(2|4|8|16|32|48|64|96)ads_v5)))|(MO_Standard_E((((2|4|8|16|20|32|48|64)s)_v3)|((2|4|6|8|16|20|32|48|64)ds_v4)|((2|4|8|16|20|32|48|64|96)ds_v5)|((2|4|8|16|32|48|64|96)ds_v6)|((2|4|8|16|32|48|64|96)ads_v5)|(C(2|4|8|16|20|32|48|64|96)(ads|as)_v5))))$", v.sku_name)))
      )
    ])
    error_message = "is not a valid sku name"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.storage_mb == null || (contains([32768, 65536, 131072, 262144, 524288, 1048576, 2097152, 4193280, 4194304, 8388608, 16777216, 33553408], v.storage_mb))
      )
    ])
    error_message = "must be one of: 32768, 65536, 131072, 262144, 524288, 1048576, 2097152, 4193280, 4194304, 8388608, 16777216, 33553408"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.storage_tier == null || (contains(["P4", "P6", "P10", "P15", "P20", "P30", "P40", "P50", "P60", "P70", "P80"], v.storage_tier))
      )
    ])
    error_message = "must be one of: \"P4\", \"P6\", \"P10\", \"P15\", \"P20\", \"P30\", \"P40\", \"P50\", \"P60\", \"P70\", \"P80\""
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.storage_type == null || (contains(["Premium_LRS", "PremiumV2_LRS"], v.storage_type))
      )
    ])
    error_message = "must be one of: \"Premium_LRS\", \"PremiumV2_LRS\""
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.storage_iops == null || (v.storage_iops >= 3000 && v.storage_iops <= 80000)
      )
    ])
    error_message = "must be between 3000 and 80000"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.storage_throughput == null || (v.storage_throughput >= 125 && v.storage_throughput <= 1200)
      )
    ])
    error_message = "must be between 125 and 1200"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.version == null || (contains(["18", "15", "14", "11", "17", "16", "13", "12"], v.version))
      )
    ])
    error_message = "must be one of: \"18\", \"15\", \"14\", \"11\", \"17\", \"16\", \"13\", \"12\""
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.zone == null || (length(v.zone) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.create_mode == null || (contains(["Default", "PointInTimeRestore", "Replica", "ReviveDropped", "GeoRestore", "Update"], v.create_mode))
      )
    ])
    error_message = "must be one of: \"Default\", \"PointInTimeRestore\", \"Replica\", \"ReviveDropped\", \"GeoRestore\", \"Update\""
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.delegated_subnet_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.delegated_subnet_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.private_dns_zone_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.private_dns_zone_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.source_server_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.source_server_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.maintenance_window == null || (v.maintenance_window.day_of_week == null || (v.maintenance_window.day_of_week >= 0 && v.maintenance_window.day_of_week <= 6))
      )
    ])
    error_message = "must be between 0 and 6"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.maintenance_window == null || (v.maintenance_window.start_hour == null || (v.maintenance_window.start_hour >= 0 && v.maintenance_window.start_hour <= 23))
      )
    ])
    error_message = "must be between 0 and 23"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.maintenance_window == null || (v.maintenance_window.start_minute == null || (v.maintenance_window.start_minute >= 0 && v.maintenance_window.start_minute <= 59))
      )
    ])
    error_message = "must be between 0 and 59"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.backup_retention_days == null || (v.backup_retention_days >= 7 && v.backup_retention_days <= 35)
      )
    ])
    error_message = "must be between 7 and 35"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.high_availability == null || (contains(["SameZone", "ZoneRedundant"], v.high_availability.mode))
      )
    ])
    error_message = "must be one of: \"SameZone\", \"ZoneRedundant\""
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.high_availability == null || (v.high_availability.standby_availability_zone == null || (length(v.high_availability.standby_availability_zone) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.replication_role == null || (contains(["None"], v.replication_role))
      )
    ])
    error_message = "must be one of: \"None\""
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\", \"SystemAssigned, UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.customer_managed_key == null || (v.customer_managed_key.primary_user_assigned_identity_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.customer_managed_key.primary_user_assigned_identity_id))))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.customer_managed_key == null || (v.customer_managed_key.geo_backup_user_assigned_identity_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.customer_managed_key.geo_backup_user_assigned_identity_id))))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.cluster == null || (v.cluster.size >= 1 && v.cluster.size <= 20)
      )
    ])
    error_message = "must be between 1 and 20"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.cluster == null || (v.cluster.default_database_name == null || (length(v.cluster.default_database_name) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.postgresql_flexible_servers : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 8 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

