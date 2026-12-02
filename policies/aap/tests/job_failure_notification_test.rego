package aap_test

import rego.v1

import data.aap

# -----------------------------------------------------------------------------
# Unit tests for job_failure_notification.rego
#
# Example payloads: tests/data/aap/payloads/job_failure_notification.json
# (loaded as data.aap.payloads.job_failure_notification.* when
# running `opa test`, referenced below via the `aap` import)
# -----------------------------------------------------------------------------

test_job_failure_notification_allows_valid if {
	payload := aap.payloads.job_failure_notification.valid
	result := aap.job_failure_notification with input as payload
	result.allowed == true
	count(result.violations) == 0
}

test_job_failure_notification_allows_wrapped_ujt_content if {
	payload := aap.payloads.job_failure_notification.wrapped_ujt_content
	result := aap.job_failure_notification with input as payload
	result.allowed == true
	count(result.violations) == 0
}

test_job_failure_notification_allows_valid_html if {
	payload := aap.payloads.job_failure_notification.valid_html
	result := aap.job_failure_notification with input as payload
	result.allowed == true
	count(result.violations) == 0
}

test_job_failure_notification_allows_safe_html_with_on_substring if {
	payload := aap.payloads.job_failure_notification.safe_html_with_on_substring
	result := aap.job_failure_notification with input as payload
	result.allowed == true
	count(result.violations) == 0
}

test_job_failure_notification_denies_bad_job_link if {
	payload := aap.payloads.job_failure_notification.bad_job_link
	result := aap.job_failure_notification with input as payload
	result.allowed == false
	count(result.violations) > 0
}

test_job_failure_notification_denies_bad_email if {
	payload := aap.payloads.job_failure_notification.bad_email
	result := aap.job_failure_notification with input as payload
	result.allowed == false
	count(result.violations) > 0
}

test_job_failure_notification_denies_empty_recipients if {
	payload := aap.payloads.job_failure_notification.empty_recipients
	result := aap.job_failure_notification with input as payload
	result.allowed == false
	count(result.violations) > 0
}

test_job_failure_notification_denies_bad_playbook_url if {
	payload := aap.payloads.job_failure_notification.bad_playbook_url
	result := aap.job_failure_notification with input as payload
	result.allowed == false
	count(result.violations) > 0
}

test_job_failure_notification_denies_bad_task_path if {
	payload := aap.payloads.job_failure_notification.bad_task_path
	result := aap.job_failure_notification with input as payload
	result.allowed == false
	count(result.violations) > 0
}

test_job_failure_notification_denies_unsafe_html if {
	payload := aap.payloads.job_failure_notification.unsafe_html
	result := aap.job_failure_notification with input as payload
	result.allowed == false
	count(result.violations) > 0
}

test_job_failure_notification_denies_invalid_ujt_content if {
	payload := aap.payloads.job_failure_notification.invalid_ujt_content
	result := aap.job_failure_notification with input as payload
	result.allowed == false
	count(result.violations) == 1
}
