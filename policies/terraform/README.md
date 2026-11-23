# Terraform policy bundle

OPA policies for HCP Terraform plan evaluation (zero-trust AWS/Azure checks). Package: `terraform`. Configure the policy set query as `data.terraform.deny` — an empty result means pass; any messages mean fail.

## Integration: HCP Terraform

HCP Terraform (and Terraform Enterprise) can evaluate this bundle against a planned run before apply. It combines the Terraform plan and run metadata into a single JSON document, passes that to OPA as `input`, and treats the query result as a list of violation messages.

**Configure the OPA query as:** `data.terraform.deny`

**Base input payload schema** (abridged — see the official docs linked below for every field):


| Field                              | Type            | Description                                                                                         |
| ---------------------------------- | --------------- | --------------------------------------------------------------------------------------------------- |
| `plan`                             | Object          | Terraform JSON plan (`format_version`, `terraform_version`, `resource_changes`, …)                  |
| `plan.resource_changes`            | List of objects | Planned creates/updates/deletes; the primary field this repo's policies evaluate                    |
| `plan.resource_changes[].address`  | String          | Full resource address (e.g. `aws_security_group.app`)                                               |
| `plan.resource_changes[].mode`     | String          | Usually `managed` (vs `data`)                                                                       |
| `plan.resource_changes[].type`     | String          | Resource type (e.g. `aws_instance`, `azurerm_network_security_group`)                               |
| `plan.resource_changes[].change`   | Object          | `actions` (`create` / `update` / `delete` / …), `before`, `after`                                   |
| `run`                              | Object          | Run metadata for the workspace executing the plan                                                   |
| `run.organization.name`            | String          | HCP Terraform organization name                                                                     |
| `run.workspace.name`               | String          | Workspace name                                                                                      |


Abbreviated example input payload:

```json
{
  "plan": {
    "format_version": "1.2",
    "terraform_version": "1.9.0",
    "resource_changes": [
      {
        "address": "aws_security_group.app",
        "mode": "managed",
        "type": "aws_security_group",
        "name": "app",
        "change": {
          "actions": ["create"],
          "after": {
            "ingress": [
              {
                "from_port": 443,
                "to_port": 443,
                "protocol": "tcp",
                "cidr_blocks": ["10.0.0.0/8"]
              }
            ]
          }
        }
      }
    ]
  },
  "run": {
    "organization": { "name": "autodotes" },
    "workspace": { "name": "aws-prod" }
  }
}
```

**Expected output** — `data.terraform.deny` is a **set of strings**. HCP Terraform treats an empty set as a pass and any messages as a failure:


| Result                         | Meaning                                      |
| ------------------------------ | -------------------------------------------- |
| `[]` (empty)                   | Policy passed                                |
| `["🚫 …", …]` (one or more)    | Policy failed; each string is a violation    |


Example failing evaluation:

```json
[
  "🚫 aws_security_group.app ingress allows 0.0.0.0/0."
]
```

The example payloads under [`tests/data/terraform/payloads/`](../../tests/data/terraform/payloads/) follow this input schema — see the [testing guide](../../tests/README.md).

**Official HashiCorp documentation:**

- [Define Open Policy Agent policies for HCP Terraform](https://developer.hashicorp.com/terraform/cloud-docs/policy-enforcement/define-policies/opa) — OPA query, input shape (`input.plan` / `input.run`), and examples
- [Terraform JSON plan format](https://developer.hashicorp.com/terraform/internals/json-format) — full `resource_changes` / change representation reference
- [Policy enforcement overview](https://developer.hashicorp.com/terraform/cloud-docs/policy-enforcement) — how policy sets attach to workspaces and enforce runs
