package terraform

import data.terraform.validators
import rego.v1

# =============================================================================
# AZURE NETWORK ZERO TRUST
# =============================================================================
# Comparable to aws_network_zero_trust for Azure workloads:
# 1. No inbound NSG rules from *, 0.0.0.0/0, Internet, or Any
# 2. No NIC public IP attachments / standalone public IP creates
# 3. Managed disks must use encryption (settings or disk encryption set)
#
# HCP Terraform OPA input uses input.plan.resource_changes.
# Queried via data.terraform.deny (see deny.rego).
# =============================================================================

open_nsg_sources := {"*", "0.0.0.0/0", "Internet", "Any"}

# -----------------------------------------------------------------------------
# Open inbound NSG rules
# -----------------------------------------------------------------------------

# METADATA
# description: Deny open inbound NSG sources, public IPs, and unencrypted Azure managed disks.
# scope: document
azure_network_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "azurerm_network_security_rule"
	after := validators.after(rc)
	upper(object.get(after, "direction", "")) == "INBOUND"
	src := object.get(after, "source_address_prefix", "")
	src in open_nsg_sources
	msg := $"🚫 {rc.address} inbound source is '{src}'."
}

azure_network_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "azurerm_network_security_rule"
	after := validators.after(rc)
	upper(object.get(after, "direction", "")) == "INBOUND"
	some src in object.get(after, "source_address_prefixes", [])
	src in open_nsg_sources
	msg := $"🚫 {rc.address} inbound source is '{src}'."
}

# -----------------------------------------------------------------------------
# Public IPs (standalone + NIC attachment)
# -----------------------------------------------------------------------------

azure_network_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "azurerm_public_ip"
	msg := $"🌐 {rc.address} creates a public IP — keep workloads private."
}

azure_network_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "azurerm_network_interface"
	after := validators.after(rc)
	some ipcfg in object.get(after, "ip_configuration", [])
	pip := object.get(ipcfg, "public_ip_address_id", "")
	pip != ""
	pip != null
	msg := $"🌐 {rc.address} attaches public IP '{pip}'."
}

# -----------------------------------------------------------------------------
# Managed disk encryption
# -----------------------------------------------------------------------------

azure_network_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "azurerm_managed_disk"
	after := validators.after(rc)
	not validators.azure_disk_encrypted(after)
	msg := $"🔓 {rc.address} is not encrypted."
}
