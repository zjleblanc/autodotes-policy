package terraform_test

import rego.v1

import data.terraform

# -----------------------------------------------------------------------------
# Unit tests for azure_identity_zero_trust.rego
#
# Example payloads: tests/data/terraform/payloads/azure_identity_zero_trust.json
# -----------------------------------------------------------------------------

test_azure_identity_zero_trust_allows_valid if {
	payload := terraform.payloads.azure_identity_zero_trust.valid
	count(terraform.azure_identity_zero_trust_violations) == 0 with input as payload
	count(terraform.deny) == 0 with input as payload
}

test_azure_identity_zero_trust_denies_wildcard_role_action if {
	payload := terraform.payloads.azure_identity_zero_trust.wildcard_role_action
	count(terraform.azure_identity_zero_trust_violations) > 0 with input as payload
	count(terraform.deny) > 0 with input as payload
}

test_azure_identity_zero_trust_denies_blob_public_access if {
	payload := terraform.payloads.azure_identity_zero_trust.blob_public_access
	count(terraform.azure_identity_zero_trust_violations) > 0 with input as payload
}

test_azure_identity_zero_trust_denies_public_network_access if {
	payload := terraform.payloads.azure_identity_zero_trust.public_network_access
	count(terraform.azure_identity_zero_trust_violations) > 0 with input as payload
}
