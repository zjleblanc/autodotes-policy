package terraform_policy

import data.terraform_policy.validators
import rego.v1

# =============================================================================
# AZURE IDENTITY / STORAGE ZERO TRUST
# =============================================================================
# Comparable to aws_iam_zero_trust for Azure workloads:
# 1. No custom role definitions with Actions "*"
# 2. No storage accounts allowing blob public access or public network access
#
# HCP Terraform OPA input uses input.plan.resource_changes.
# Queried via data.terraform_policy.deny (see deny.rego).
# =============================================================================

# -----------------------------------------------------------------------------
# Wildcard role definition actions
# -----------------------------------------------------------------------------

azure_identity_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "azurerm_role_definition"
	after := validators.after(rc)
	some perm in object.get(after, "permissions", [])
	some action in object.get(perm, "actions", [])
	action == "*"
	msg := $"🔑 {rc.address} grants Action \"*\" — scope the privilege."
}

# -----------------------------------------------------------------------------
# Public storage exposure
# -----------------------------------------------------------------------------

azure_identity_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "azurerm_storage_account"
	after := validators.after(rc)
	after.allow_blob_public_access == true
	msg := $"🪣 {rc.address} has allow_blob_public_access=true."
}

azure_identity_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "azurerm_storage_account"
	after := validators.after(rc)
	after.public_network_access == "Enabled"
	msg := $"🪣 {rc.address} has public_network_access=Enabled."
}
