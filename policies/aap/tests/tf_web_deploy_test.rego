package aap_test

import rego.v1

import data.aap

# -----------------------------------------------------------------------------
# Unit tests for tf_web_deploy.rego
#
# Example payloads: tests/data/aap/payloads/tf_web_deploy.json
# (loaded as data.aap.payloads.tf_web_deploy.* when running
# `opa test`, referenced below via the `aap` import)
# -----------------------------------------------------------------------------

test_tf_web_deploy_allows_valid_vars if {
	payload := aap.payloads.tf_web_deploy.valid
	result := aap.tf_web_deploy with input as payload
	result.allowed == true
	count(result.violations) == 0
}

test_tf_web_deploy_denies_disallowed_key if {
	payload := aap.payloads.tf_web_deploy.invalid_key
	result := aap.tf_web_deploy with input as payload
	result.allowed == false
	count(result.violations) > 0
}

test_tf_web_deploy_denies_disallowed_value if {
	payload := aap.payloads.tf_web_deploy.invalid_value
	result := aap.tf_web_deploy with input as payload
	result.allowed == false
	count(result.violations) > 0
}
