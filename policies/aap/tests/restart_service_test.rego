package aap_test

import rego.v1

import data.aap

# -----------------------------------------------------------------------------
# Unit tests for restart_service.rego
#
# Example payloads: tests/data/aap/payloads/restart_service.json
# (loaded as data.aap.payloads.restart_service.* when running
# `opa test`, referenced below via the `aap` import)
# -----------------------------------------------------------------------------

test_restart_service_allows_valid_service if {
	payload := aap.payloads.restart_service.valid_service
	result := aap.restart_service with input as payload
	result.allowed == true
	count(result.violations) == 0
}

test_restart_service_denies_banned_service if {
	payload := aap.payloads.restart_service.banned_service
	result := aap.restart_service with input as payload
	result.allowed == false
	count(result.violations) > 0
	"What are you thinking? Bill Lumbergh will fire you on the spot! 🔥" in result.violations
}

test_restart_service_denies_missing_service if {
	payload := aap.payloads.restart_service.missing_service
	result := aap.restart_service with input as payload
	result.allowed == false
	count(result.violations) > 0
}

test_restart_service_denies_missing_ritm if {
	payload := aap.payloads.restart_service.missing_ritm
	result := aap.restart_service with input as payload
	result.allowed == false
	count(result.violations) > 0
}

test_restart_service_denies_bad_ritm_sys_id if {
	payload := aap.payloads.restart_service.bad_ritm_sys_id
	result := aap.restart_service with input as payload
	result.allowed == false
	count(result.violations) > 0
}
