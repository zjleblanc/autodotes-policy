package terraform_policy_test

import rego.v1

import data.terraform_policy

# -----------------------------------------------------------------------------
# Unit tests for azure_network_zero_trust.rego
#
# Example payloads: tests/data/terraform_policy/payloads/azure_network_zero_trust.json
# -----------------------------------------------------------------------------

test_azure_network_zero_trust_allows_valid if {
	payload := terraform_policy.payloads.azure_network_zero_trust.valid
	count(terraform_policy.azure_network_zero_trust_violations) == 0 with input as payload
	count(terraform_policy.deny) == 0 with input as payload
}

test_azure_network_zero_trust_denies_open_nsg_inbound if {
	payload := terraform_policy.payloads.azure_network_zero_trust.open_nsg_inbound
	count(terraform_policy.azure_network_zero_trust_violations) > 0 with input as payload
	count(terraform_policy.deny) > 0 with input as payload
}

test_azure_network_zero_trust_denies_public_ip_create if {
	payload := terraform_policy.payloads.azure_network_zero_trust.public_ip_create
	count(terraform_policy.azure_network_zero_trust_violations) > 0 with input as payload
}

test_azure_network_zero_trust_denies_nic_public_ip if {
	payload := terraform_policy.payloads.azure_network_zero_trust.nic_public_ip
	count(terraform_policy.azure_network_zero_trust_violations) > 0 with input as payload
}

test_azure_network_zero_trust_denies_unencrypted_disk if {
	payload := terraform_policy.payloads.azure_network_zero_trust.unencrypted_disk
	count(terraform_policy.azure_network_zero_trust_violations) > 0 with input as payload
}
