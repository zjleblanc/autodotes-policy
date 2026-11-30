package aap.validators

import rego.v1

# -----------------------------------------------------------------------------
# Shared time / change-window validators
#
# Wall-clock checks against Central Time (America/Chicago — CST/CDT). Reusable
# by any policy that needs "only during working hours" gating.
#
# This file lives in the `aap.validators` sub-namespace and is
# only imported by policies that actually use it:
#
#   import data.aap.validators
#
#   some_policy_violations contains msg if {
#       some msg in validators.working_hours_violations
#   }
# -----------------------------------------------------------------------------

# Mon–Fri 09:00–17:00 America/Chicago (CST in winter, CDT in summer)
working_hours_tz := "America/Chicago"
working_hours_start_hour := 9
working_hours_end_hour := 17
working_days := {"Monday", "Tuesday", "Wednesday", "Thursday", "Friday"}

now_ns := time.now_ns()
local_time := [now_ns, working_hours_tz]
local_hour := time.clock(local_time)[0]
local_weekday := time.weekday(local_time)

outside_clock_hours if {
	local_hour < working_hours_start_hour
}

outside_clock_hours if {
	local_hour >= working_hours_end_hour
}

# Weekend — change window is weekdays only
working_hours_violations contains msg if {
	not local_weekday in working_days
	msg := $"📅 Change window is Mon–Fri only. Today is {local_weekday} ({working_hours_tz})."
}

# Weekday but outside 09:00–17:00 local
working_hours_violations contains msg if {
	local_weekday in working_days
	outside_clock_hours
	window := $"{working_hours_start_hour}:00–{working_hours_end_hour}:00 {working_hours_tz}"
	msg := $"⏰ Outside {window}. Hour now: {local_hour}."
}
