package aap_test

import rego.v1

import data.aap

# -----------------------------------------------------------------------------
# Unit tests for deny.rego
#
# Example payloads: tests/data/aap/payloads/deny.json
# (loaded as data.aap.payloads.deny.* when running `opa test`,
# referenced below via the `aap` import)
# -----------------------------------------------------------------------------

test_deny_blocks_generic_job if {
	payload := aap.payloads.deny.generic
	result := aap.deny with input as payload
	result.allowed == false
	count(result.violations) > 0
}

test_deny_blocks_even_with_no_input if {
	result := aap.deny with input as {}
	result.allowed == false
	count(result.violations) > 0
}
