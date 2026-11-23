# AAP policy bundle

OPA policies for Ansible Automation Platform (AAP) job-launch enforcement. Package: `aap`. Bundle query decisions are shaped as `{ "allowed": bool, "violations": [...] }` (see below).

## Integration: Ansible Automation Platform

AAP can call out to this repo's OPA bundles at job launch time to enforce policy before a job runs. When a job template with policy enforcement enabled is launched, AAP sends OPA the full job context as JSON `input`, and OPA responds with an allow/deny decision.

**Base input payload schema** (abridged — see the official docs linked below for every field):


| Field                   | Type            | Description                                                                                  |
| ----------------------- | --------------- | -------------------------------------------------------------------------------------------- |
| `id`                    | Integer         | The job's unique identifier                                                                  |
| `name`                  | String          | Job template name                                                                            |
| `extra_vars`            | JSON            | Extra variables provided for job execution — the primary field this repo's policies evaluate |
| `job_template`          | Object          | `id`, `name`, `job_type` of the job template                                                 |
| `job_type`              | String          | `run`, `check`, or `scan`                                                                    |
| `launch_type`           | String          | How the job was launched (`manual`, `scheduled`, `webhook`, `workflow`, etc.)                |
| `launched_by`           | Object          | `id`, `name`, `type` of the user or system that launched the job                             |
| `organization`          | Object          | `id`, `name` of the owning organization                                                      |
| `inventory`             | Object          | Inventory details (`id`, `name`, `total_hosts`, etc.)                                        |
| `project`               | Object          | SCM project details (`scm_type`, `scm_url`, `scm_branch`, etc.)                              |
| `credentials`           | List of objects | Credentials attached to the job                                                              |
| `execution_environment` | Object          | Execution environment `id`, `name`, `image`                                                  |


Full example input payload (click to expand)

```json
{
  "id": 70,
  "name": "Demo Job Template",
  "created": "2025-03-19T19:07:03.329426Z",
  "created_by": { "id": 1, "username": "admin", "is_superuser": true, "teams": [] },
  "credentials": [
    {
      "id": 3,
      "name": "Example Machine Credential",
      "description": "",
      "organization": null,
      "credential_type": 1,
      "managed": false,
      "kind": "ssh",
      "cloud": false,
      "kubernetes": false
    }
  ],
  "execution_environment": {
    "id": 2,
    "name": "Default execution environment",
    "image": "registry.redhat.io/ansible-automation-platform-25/ee-supported-rhel8@sha256:...",
    "pull": ""
  },
  "extra_vars": { "example": "value" },
  "forks": 0,
  "hosts_count": 0,
  "instance_group": { "id": 2, "name": "default", "capacity": 0, "jobs_running": 1, "jobs_total": 38, "max_concurrent_jobs": 0, "max_forks": 0 },
  "inventory": { "id": 1, "name": "Demo Inventory", "description": "", "kind": "", "total_hosts": 1, "total_groups": 0, "has_inventory_sources": false, "total_inventory_sources": 0, "has_active_failures": false, "hosts_with_active_failures": 0, "inventory_sources": [] },
  "job_template": { "id": 7, "name": "Demo Job Template", "job_type": "run" },
  "job_type": "run",
  "job_type_name": "job",
  "labels": [{ "id": 1, "name": "Demo label", "organization": { "id": 1, "name": "Default" } }],
  "launch_type": "workflow",
  "limit": "",
  "launched_by": { "id": 1, "name": "admin", "type": "user", "url": "/api/v2/users/1/" },
  "organization": { "id": 1, "name": "Default" },
  "playbook": "hello_world.yml",
  "project": { "id": 6, "name": "Demo Project", "status": "successful", "scm_type": "git", "scm_url": "https://github.com/ansible/ansible-tower-samples", "scm_branch": "", "scm_refspec": "", "scm_clean": false, "scm_track_submodules": false, "scm_delete_on_update": false },
  "scm_branch": "",
  "scm_revision": "",
  "workflow_job": { "id": 69, "name": "Demo Workflow" },
  "workflow_job_template": { "id": 10, "name": "Demo Workflow", "job_type": null }
}
```

**Expected output schema** — every policy in this bundle returns this shape:

```json
{
  "allowed": false,
  "violations": [
    "No job execution is allowed 🙅"
  ]
}
```


| Field        | Type            | Description                                                              |
| ------------ | --------------- | ------------------------------------------------------------------------ |
| `allowed`    | Boolean         | Whether the action is permitted                                          |
| `violations` | List of strings | Reasons why the action is not permitted (empty when `allowed` is `true`) |


The example payloads under [`tests/data/aap/payloads/`](../../tests/data/aap/payloads/) follow this exact schema — see the [testing guide](../../tests/README.md).

**Official Red Hat documentation:**

- [Policy enforcement input and output options](https://docs.redhat.com/en/documentation/red_hat_ansible_automation_platform/2.7/integrate-ref_pac_inputs_outputs) — the full input/output reference this section summarizes
- [Implement policy enforcement](https://docs.redhat.com/en/documentation/red_hat_ansible_automation_platform/2.7/integrate-assembly_controller_pac) — configuring OPA server settings and enforcement points in AAP
- [Integrate with the external policy engine Open Policy Agent (OPA)](https://docs.redhat.com/en/documentation/red_hat_ansible_automation_platform/2.7/integrate-integrate_with_the_external_policy_engine_open_policy_agent__opa_) — how AAP supports OPA integration end-to-end
