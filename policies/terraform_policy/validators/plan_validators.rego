package terraform_policy.validators

import rego.v1

# -----------------------------------------------------------------------------
# Shared HCP Terraform plan helpers
#
# Helpers for inspecting input.plan.resource_changes from HCP Terraform OPA
# evaluations. Policy files import this as:
#
#   import data.terraform_policy.validators
#
#   some rc in validators.managed_creates_or_updates
# -----------------------------------------------------------------------------

# Full plan object with safe fallback
plan := object.get(input, "plan", {})

# True when a change includes create or update (ignore delete / no-op only)
is_create_or_update(change) if {
	actions := object.get(change, "actions", [])
	some a in actions
	a in {"create", "update"}
}

# Managed resources being created or updated
managed_creates_or_updates contains rc if {
	some rc in object.get(plan, "resource_changes", [])
	rc.mode == "managed"
	is_create_or_update(rc.change)
}

# Open / world CIDRs that break zero-trust network posture
open_cidr(cidr) if {
	cidr in {"0.0.0.0/0", "::/0"}
}

# after block for a resource change, defaulting to empty object
after(rc) := object.get(object.get(rc, "change", {}), "after", {})

# Decode IAM/policy documents that arrive as JSON strings or objects
policy_document(raw) := doc if {
	is_string(raw)
	doc := json.unmarshal(raw)
}

policy_document(raw) := raw if {
	is_object(raw)
}

# Values that may be a single item or an array (Action, Resource, Statement)
as_list(v) := v if {
	is_array(v)
}

as_list(v) := [v] if {
	is_string(v)
}

as_list(v) := [v] if {
	is_object(v)
}

statement_has_star(field) if {
	some item in as_list(field)
	item == "*"
}

# Walk Statement whether it is an object or an array of objects
policy_statements(doc) := as_list(object.get(doc, "Statement", []))

# Azure managed disk is encrypted via DES id or encryption_settings.enabled
azure_disk_encrypted(after) if {
	id := object.get(after, "disk_encryption_set_id", null)
	is_string(id)
	id != ""
}

azure_disk_encrypted(after) if {
	settings := object.get(after, "encryption_settings", [])
	is_array(settings)
	count(settings) > 0
	settings[0].enabled == true
}

azure_disk_encrypted(after) if {
	settings := object.get(after, "encryption_settings", null)
	is_object(settings)
	settings.enabled == true
}
