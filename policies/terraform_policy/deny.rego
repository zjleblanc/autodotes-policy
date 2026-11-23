package terraform_policy

import rego.v1

# =============================================================================
# HCP TERRAFORM ZERO-TRUST DENY ENTRYPOINT
# =============================================================================
# Aggregates all domain violation sets into a single `deny` set for HCP
# Terraform OPA policy enforcement.
#
# Configure the policy set query as: data.terraform_policy.deny
# Empty result => pass; any messages => fail.
# =============================================================================

# METADATA
# description: HCP Terraform zero-trust deny set. Query data.terraform_policy.deny.
# entrypoint: true
deny contains msg if {
	some msg in aws_network_zero_trust_violations
}

deny contains msg if {
	some msg in aws_iam_zero_trust_violations
}

deny contains msg if {
	some msg in azure_network_zero_trust_violations
}

deny contains msg if {
	some msg in azure_identity_zero_trust_violations
}
