package aap

import data.aap.validators
import rego.v1

# =============================================================================
# WORKING HOURS POLICY
# =============================================================================
# Enforces a change window of Mon–Fri 09:00–17:00 America/Chicago (CST/CDT) by:
# 1. Denying launches on Saturday and Sunday
# 2. Denying launches outside 09:00–17:00 local Central Time
#
# Uses OPA's time library (time.now_ns / time.clock / time.weekday) — see
# validators/time_validators.rego for the shared checks.
#
# =============================================================================

# -----------------------------------------------------------------------------
# VALIDATION RULES
# -----------------------------------------------------------------------------

# Fold in the shared working-hours / change-window checks
working_hours_violations contains msg if {
	some msg in validators.working_hours_violations
}

# -----------------------------------------------------------------------------
# POLICY DECISION
# -----------------------------------------------------------------------------

# METADATA
# description: Allow launches only Mon–Fri 09:00–17:00 America/Chicago (CST/CDT).
# entrypoint: true
default working_hours := {
	"allowed": true,
	"violations": [],
}

working_hours := result if {
	count(working_hours_violations) > 0
	result := {
		"allowed": false,
		"violations": working_hours_violations,
	}
}
