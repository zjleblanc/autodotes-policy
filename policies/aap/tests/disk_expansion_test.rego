package aap_test

import rego.v1

import data.aap

# -----------------------------------------------------------------------------
# Unit tests for disk_expansion.rego
#
# Example payloads: tests/data/aap/payloads/disk_expansion.json
# (loaded as data.aap.payloads.disk_expansion.* when running
# `opa test`, referenced below via the `aap` import)
# -----------------------------------------------------------------------------

test_disk_expansion_allows_valid_growth if {
	payload := aap.payloads.disk_expansion.valid_growth
	result := aap.disk_expansion with input as payload
	result.allowed == true
	count(result.violations) == 0
}

test_disk_expansion_allows_valid_target if {
	payload := aap.payloads.disk_expansion.valid_target
	result := aap.disk_expansion with input as payload
	result.allowed == true
	count(result.violations) == 0
}

test_disk_expansion_denies_invalid_unit if {
	payload := aap.payloads.disk_expansion.invalid_unit
	result := aap.disk_expansion with input as payload
	result.allowed == false
	count(result.violations) > 0
}

test_disk_expansion_denies_no_growth_or_target if {
	payload := aap.payloads.disk_expansion.no_growth_or_target
	result := aap.disk_expansion with input as payload
	result.allowed == false
	count(result.violations) > 0
}

test_disk_expansion_denies_missing_ritm if {
	payload := aap.payloads.disk_expansion.missing_ritm
	result := aap.disk_expansion with input as payload
	result.allowed == false
	count(result.violations) > 0
}

test_disk_expansion_denies_bad_ritm_format if {
	payload := aap.payloads.disk_expansion.bad_ritm_format
	result := aap.disk_expansion with input as payload
	result.allowed == false
	count(result.violations) > 0
}
