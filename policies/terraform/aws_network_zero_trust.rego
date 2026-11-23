package terraform

import data.terraform.validators
import rego.v1

# =============================================================================
# AWS NETWORK ZERO TRUST
# =============================================================================
# Enforces network zero-trust posture on AWS resources in an HCP Terraform plan:
# 1. No security group ingress/egress open to 0.0.0.0/0 or ::/0
# 2. No EC2 instances associating a public IP
# 3. EBS volumes (standalone and instance block devices) must be encrypted
#
# HCP Terraform OPA input (abbreviated):
# {
#   "plan": { "resource_changes": [ ... ] },
#   "run": { "workspace": { "name": "..." }, "organization": { "name": "..." } }
# }
#
# Queried via data.terraform.deny (see deny.rego).
# =============================================================================

# -----------------------------------------------------------------------------
# Open security group CIDRs
# -----------------------------------------------------------------------------

# METADATA
# description: Deny open SG CIDRs, public EC2 IPs, and unencrypted EBS in Terraform plans.
# scope: document
aws_network_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "aws_security_group"
	after := validators.after(rc)
	some rule in object.get(after, "ingress", [])
	some cidr in object.get(rule, "cidr_blocks", [])
	validators.open_cidr(cidr)
	msg := $"🚫 {rc.address} ingress allows {cidr}."
}

aws_network_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "aws_security_group"
	after := validators.after(rc)
	some rule in object.get(after, "ingress", [])
	some cidr in object.get(rule, "ipv6_cidr_blocks", [])
	validators.open_cidr(cidr)
	msg := $"🚫 {rc.address} ingress allows {cidr}."
}

aws_network_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "aws_security_group"
	after := validators.after(rc)
	some rule in object.get(after, "egress", [])
	some cidr in object.get(rule, "cidr_blocks", [])
	validators.open_cidr(cidr)
	msg := $"🚫 {rc.address} egress allows {cidr}."
}

aws_network_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "aws_security_group_rule"
	after := validators.after(rc)
	some cidr in object.get(after, "cidr_blocks", [])
	validators.open_cidr(cidr)
	msg := $"🚫 {rc.address} allows {cidr}."
}

aws_network_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "aws_security_group_rule"
	after := validators.after(rc)
	some cidr in object.get(after, "ipv6_cidr_blocks", [])
	validators.open_cidr(cidr)
	msg := $"🚫 {rc.address} allows {cidr}."
}

# -----------------------------------------------------------------------------
# Public IPs on instances
# -----------------------------------------------------------------------------

aws_network_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "aws_instance"
	after := validators.after(rc)
	after.associate_public_ip_address == true
	msg := $"🌐 {rc.address} associates a public IP — keep workloads private."
}

# -----------------------------------------------------------------------------
# EBS encryption
# -----------------------------------------------------------------------------

aws_network_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "aws_ebs_volume"
	after := validators.after(rc)
	object.get(after, "encrypted", false) != true
	msg := $"🔓 {rc.address} is not encrypted."
}

aws_network_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "aws_instance"
	after := validators.after(rc)
	root := object.get(after, "root_block_device", [])
	is_array(root)
	count(root) > 0
	object.get(root[0], "encrypted", false) != true
	msg := $"🔓 {rc.address} root_block_device is not encrypted."
}

aws_network_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "aws_instance"
	after := validators.after(rc)

	# Terraform sometimes flattens a single root_block_device as an object
	root := object.get(after, "root_block_device", null)
	is_object(root)
	object.get(root, "encrypted", false) != true
	msg := $"🔓 {rc.address} root_block_device is not encrypted."
}

aws_network_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "aws_instance"
	after := validators.after(rc)
	some ebs in object.get(after, "ebs_block_device", [])
	object.get(ebs, "encrypted", false) != true
	msg := $"🔓 {rc.address} ebs_block_device is not encrypted."
}
