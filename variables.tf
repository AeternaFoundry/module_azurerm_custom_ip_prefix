variable "custom_ip_prefixes" {
  description = <<EOT
Map of custom_ip_prefixes, attributes below
Required:
    - cidr
    - location
    - name
    - resource_group_name
Optional:
    - commissioning_enabled
    - internet_advertising_disabled
    - parent_custom_ip_prefix_id
    - roa_validity_end_date
    - tags
    - wan_validation_signed_message
    - zones
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    cidr                          = string
    location                      = string
    name                          = string
    resource_group_name           = string
    commissioning_enabled         = optional(bool)
    internet_advertising_disabled = optional(bool)
    parent_custom_ip_prefix_id    = optional(string)
    roa_validity_end_date         = optional(string)
    tags                          = optional(map(string))
    wan_validation_signed_message = optional(string)
    zones                         = optional(set(string))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.custom_ip_prefixes : (
        can(regex("^([a-zA-Z0-9]|[a-zA-Z0-9][a-zA-Z0-9_.-]{0,78}[a-zA-Z0-9_])$", v.name))
      )
    ])
    error_message = "must be between 1 and 80 characters in length, begin with a letter or number, end with a letter, number or underscore, and may contain only letters, numbers, underscores, periods or hyphens"
  }
  validation {
    condition = alltrue([
      for k, v in var.custom_ip_prefixes : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.custom_ip_prefixes : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.custom_ip_prefixes : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.custom_ip_prefixes : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.custom_ip_prefixes : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.custom_ip_prefixes : (
        v.parent_custom_ip_prefix_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.parent_custom_ip_prefix_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.custom_ip_prefixes : (
        v.wan_validation_signed_message == null || (length(v.wan_validation_signed_message) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.custom_ip_prefixes : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  validation {
    condition = alltrue([
      for k, v in var.custom_ip_prefixes : (
        v.zones == null || (alltrue([for x in v.zones : length(x) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

