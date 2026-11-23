package terraform

import data.terraform.validators
import rego.v1

# =============================================================================
# AWS IAM / S3 ZERO TRUST
# =============================================================================
# Enforces identity and data-exposure zero-trust posture on AWS:
# 1. No IAM policy documents with Action or Resource of "*"
# 2. S3 public access block must keep all four blocks enabled
# 3. No public canned S3 ACLs
#
# HCP Terraform OPA input uses input.plan.resource_changes.
# Queried via data.terraform.deny (see deny.rego).
# =============================================================================

iam_policy_types := {"aws_iam_policy", "aws_iam_role_policy"}

public_s3_acls := {"public-read", "public-read-write", "authenticated-read"}

# -----------------------------------------------------------------------------
# Wildcard IAM Action / Resource
# -----------------------------------------------------------------------------

# METADATA
# description: Deny wildcard IAM Action/Resource, open S3 public access, and public S3 ACLs.
# scope: document
aws_iam_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type in iam_policy_types
	after := validators.after(rc)
	doc := validators.policy_document(object.get(after, "policy", {}))
	some stmt in validators.policy_statements(doc)
	validators.statement_has_star(object.get(stmt, "Action", []))
	msg := $"🔑 {rc.address} grants Action \"*\" — scope the privilege."
}

aws_iam_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type in iam_policy_types
	after := validators.after(rc)
	doc := validators.policy_document(object.get(after, "policy", {}))
	some stmt in validators.policy_statements(doc)
	validators.statement_has_star(object.get(stmt, "Resource", []))
	msg := $"🔑 {rc.address} grants Resource \"*\" — scope the privilege."
}

# -----------------------------------------------------------------------------
# S3 public access block
# -----------------------------------------------------------------------------

aws_iam_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "aws_s3_bucket_public_access_block"
	after := validators.after(rc)
	after.block_public_acls == false
	msg := $"🪣 {rc.address} has block_public_acls=false."
}

aws_iam_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "aws_s3_bucket_public_access_block"
	after := validators.after(rc)
	after.block_public_policy == false
	msg := $"🪣 {rc.address} has block_public_policy=false."
}

aws_iam_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "aws_s3_bucket_public_access_block"
	after := validators.after(rc)
	after.ignore_public_acls == false
	msg := $"🪣 {rc.address} has ignore_public_acls=false."
}

aws_iam_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "aws_s3_bucket_public_access_block"
	after := validators.after(rc)
	after.restrict_public_buckets == false
	msg := $"🪣 {rc.address} has restrict_public_buckets=false."
}

# -----------------------------------------------------------------------------
# Public S3 ACLs
# -----------------------------------------------------------------------------

aws_iam_zero_trust_violations contains msg if {
	some rc in validators.managed_creates_or_updates
	rc.type == "aws_s3_bucket_acl"
	after := validators.after(rc)
	acl := object.get(after, "acl", "")
	acl in public_s3_acls
	msg := $"🪣 {rc.address} uses public ACL '{acl}'."
}
