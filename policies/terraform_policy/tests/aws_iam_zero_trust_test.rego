package terraform_policy_test

import rego.v1

import data.terraform_policy

# -----------------------------------------------------------------------------
# Unit tests for aws_iam_zero_trust.rego
#
# Example payloads: tests/data/terraform_policy/payloads/aws_iam_zero_trust.json
# -----------------------------------------------------------------------------

test_aws_iam_zero_trust_allows_valid if {
	payload := terraform_policy.payloads.aws_iam_zero_trust.valid
	count(terraform_policy.aws_iam_zero_trust_violations) == 0 with input as payload
	count(terraform_policy.deny) == 0 with input as payload
}

test_aws_iam_zero_trust_denies_wildcard_action if {
	payload := terraform_policy.payloads.aws_iam_zero_trust.wildcard_action
	count(terraform_policy.aws_iam_zero_trust_violations) > 0 with input as payload
	count(terraform_policy.deny) > 0 with input as payload
}

test_aws_iam_zero_trust_denies_wildcard_resource if {
	payload := terraform_policy.payloads.aws_iam_zero_trust.wildcard_resource
	count(terraform_policy.aws_iam_zero_trust_violations) > 0 with input as payload
}

test_aws_iam_zero_trust_denies_public_access_block_disabled if {
	payload := terraform_policy.payloads.aws_iam_zero_trust.public_access_block_disabled
	count(terraform_policy.aws_iam_zero_trust_violations) > 0 with input as payload
}

test_aws_iam_zero_trust_denies_public_acl if {
	payload := terraform_policy.payloads.aws_iam_zero_trust.public_acl
	count(terraform_policy.aws_iam_zero_trust_violations) > 0 with input as payload
}
