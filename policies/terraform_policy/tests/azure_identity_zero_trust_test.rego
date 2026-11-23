package terraform_policy_test

import rego.v1

import data.terraform_policy

# -----------------------------------------------------------------------------
# Unit tests for azure_identity_zero_trust.rego
#
# Example payloads: tests/data/terraform_policy/payloads/azure_identity_zero_trust.json
# -----------------------------------------------------------------------------

test_azure_identity_zero_trust_allows_valid if {
	payload := terraform_policy.payloads.azure_identity_zero_trust.valid
	count(terraform_policy.azure_identity_zero_trust_violations) == 0 with input as payload
	count(terraform_policy.deny) == 0 with input as payload
}

test_azure_identity_zero_trust_denies_wildcard_role_action if {
	payload := terraform_policy.payloads.azure_identity_zero_trust.wildcard_role_action
	count(terraform_policy.azure_identity_zero_trust_violations) > 0 with input as payload
	count(terraform_policy.deny) > 0 with input as payload
}

test_azure_identity_zero_trust_denies_blob_public_access if {
	payload := terraform_policy.payloads.azure_identity_zero_trust.blob_public_access
	count(terraform_policy.azure_identity_zero_trust_violations) > 0 with input as payload
}

test_azure_identity_zero_trust_denies_public_network_access if {
	payload := terraform_policy.payloads.azure_identity_zero_trust.public_network_access
	count(terraform_policy.azure_identity_zero_trust_violations) > 0 with input as payload
}
