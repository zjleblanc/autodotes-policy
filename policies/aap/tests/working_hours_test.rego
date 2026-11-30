package aap_test

import rego.v1

import data.aap

# -----------------------------------------------------------------------------
# Unit tests for working_hours.rego
#
# Example payloads: tests/data/aap/payloads/working_hours.json
# (loaded as data.aap.payloads.working_hours.* when running `opa test`,
# referenced below via the `aap` import)
#
# Wall-clock is mocked via `with time.now_ns as <ns>` (America/Chicago / CST).
# Fixed timestamps (UTC-6 winter):
#   Mon 2026-01-12 10:00 CST → 1768233600000000000  (allowed)
#   Mon 2026-01-12 17:00 CST → 1768258800000000000  (outside_hours)
#   Sat 2026-01-10 10:00 CST → 1768060800000000000  (weekend)
# -----------------------------------------------------------------------------

test_working_hours_allows_valid if {
	payload := aap.payloads.working_hours.valid
	result := aap.working_hours with input as payload with time.now_ns as 1768233600000000000
	result.allowed == true
	count(result.violations) == 0
}

test_working_hours_denies_outside_hours if {
	payload := aap.payloads.working_hours.outside_hours
	result := aap.working_hours with input as payload with time.now_ns as 1768258800000000000
	result.allowed == false
	count(result.violations) > 0
}

test_working_hours_denies_weekend if {
	payload := aap.payloads.working_hours.weekend
	result := aap.working_hours with input as payload with time.now_ns as 1768060800000000000
	result.allowed == false
	count(result.violations) > 0
}
