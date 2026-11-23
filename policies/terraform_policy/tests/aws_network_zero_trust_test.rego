package terraform_policy_test

import rego.v1

import data.terraform_policy

# -----------------------------------------------------------------------------
# Unit tests for aws_network_zero_trust.rego
#
# Example payloads: tests/data/terraform_policy/payloads/aws_network_zero_trust.json
# -----------------------------------------------------------------------------

test_aws_network_zero_trust_allows_valid if {
	payload := terraform_policy.payloads.aws_network_zero_trust.valid
	count(terraform_policy.aws_network_zero_trust_violations) == 0 with input as payload
	count(terraform_policy.deny) == 0 with input as payload
}

test_aws_network_zero_trust_denies_open_sg_ingress if {
	payload := terraform_policy.payloads.aws_network_zero_trust.open_sg_ingress
	count(terraform_policy.aws_network_zero_trust_violations) > 0 with input as payload
	count(terraform_policy.deny) > 0 with input as payload
}

test_aws_network_zero_trust_denies_open_sg_rule if {
	payload := terraform_policy.payloads.aws_network_zero_trust.open_sg_rule
	count(terraform_policy.aws_network_zero_trust_violations) > 0 with input as payload
}

test_aws_network_zero_trust_denies_public_ip_instance if {
	payload := terraform_policy.payloads.aws_network_zero_trust.public_ip_instance
	count(terraform_policy.aws_network_zero_trust_violations) > 0 with input as payload
}

test_aws_network_zero_trust_denies_unencrypted_ebs if {
	payload := terraform_policy.payloads.aws_network_zero_trust.unencrypted_ebs
	count(terraform_policy.aws_network_zero_trust_violations) > 0 with input as payload
}

test_aws_network_zero_trust_denies_unencrypted_root_block if {
	payload := terraform_policy.payloads.aws_network_zero_trust.unencrypted_root_block
	count(terraform_policy.aws_network_zero_trust_violations) > 0 with input as payload
}
