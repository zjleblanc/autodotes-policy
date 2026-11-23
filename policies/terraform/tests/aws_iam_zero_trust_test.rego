package terraform_test

import rego.v1

import data.terraform

# -----------------------------------------------------------------------------
# Unit tests for aws_iam_zero_trust.rego
#
# Example payloads: tests/data/terraform/payloads/aws_iam_zero_trust.json
# -----------------------------------------------------------------------------

test_aws_iam_zero_trust_allows_valid if {
	payload := terraform.payloads.aws_iam_zero_trust.valid
	count(terraform.aws_iam_zero_trust_violations) == 0 with input as payload
	count(terraform.deny) == 0 with input as payload
}

test_aws_iam_zero_trust_denies_wildcard_action if {
	payload := terraform.payloads.aws_iam_zero_trust.wildcard_action
	count(terraform.aws_iam_zero_trust_violations) > 0 with input as payload
	count(terraform.deny) > 0 with input as payload
}

test_aws_iam_zero_trust_denies_wildcard_resource if {
	payload := terraform.payloads.aws_iam_zero_trust.wildcard_resource
	count(terraform.aws_iam_zero_trust_violations) > 0 with input as payload
}

test_aws_iam_zero_trust_denies_public_access_block_disabled if {
	payload := terraform.payloads.aws_iam_zero_trust.public_access_block_disabled
	count(terraform.aws_iam_zero_trust_violations) > 0 with input as payload
}

test_aws_iam_zero_trust_denies_public_acl if {
	payload := terraform.payloads.aws_iam_zero_trust.public_acl
	count(terraform.aws_iam_zero_trust_violations) > 0 with input as payload
}
