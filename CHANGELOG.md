# Changelog

## 2026-12-02 — Tolerate wrapped ujt_content JSON

### Changed
- `policies/aap/job_failure_notification.rego`: slice `ujt_content` from the first `{` to the last `}` before validate/unmarshal so prose or markdown fences around the object no longer fail the policy.

### Added
- `wrapped_ujt_content` payload and allow test covering markdown-fenced `ujt_content`.

## 2026-11-30 — Add AAP working-hours change window

### Added
- `policies/aap/working_hours.rego`: entrypoint that allows job launches only Mon–Fri 09:00–17:00 America/Chicago (CST/CDT), based on wall-clock time via OPA's `time` library.
- `policies/aap/validators/time_validators.rego`: shared weekend and outside-hours violation rules (`time.now_ns` / `time.clock` / `time.weekday`).
- `policies/aap/tests/working_hours_test.rego` and `tests/data/aap/payloads/working_hours.json`: unit tests with mocked `time.now_ns` for in-window, after-hours, and weekend cases.

## 2026-11-30 — Fix pre-commit Rego hooks for cross-package imports

### Fixed
- `.pre-commit-config.yaml`: `regal-lint` and `opa-check` now lint/check the whole `policies/` tree (`pass_filenames: false`), matching CI. Per-file runs could not resolve imports like `data.aap.validators` / `data.terraform.validators`.
- `config.yaml`: indented the PEM public key under the `key: |` block so the file is valid YAML (`check-yaml`).

## 2026-11-22 — Split policy integration docs per bundle

### Added
- `policies/aap/README.md`: AAP OPA integration guide (input/output schema, example payload, Red Hat docs) moved out of the root README.
- `policies/terraform/README.md`: equivalent HCP Terraform OPA guide (`input.plan` / `input.run`, `data.terraform.deny`, HashiCorp docs).

### Changed
- Root `README.md`: removed Integrations section; Project Structure is now a vertical Mermaid hierarchy with links to the per-bundle READMEs.
- `tests/README.md`: payload schema links point at the new AAP and Terraform READMEs.

## 2026-11-22 — Add Terraform policy METADATA for registry listings

### Added
- OPA `# METADATA` descriptions on the four Terraform domain policies (`aws_network_zero_trust`, `aws_iam_zero_trust`, `azure_network_zero_trust`, `azure_identity_zero_trust`) so the Pages registry index can show summaries next to each policy file (`scope: document` for incremental `*_violations` rules).
- `.cursor/rules/policy-metadata-registry.mdc`: require registry-facing METADATA descriptions on policy files under `policies/`.

## 2026-11-22 — Rename policy packages and bundle artifact suffix

### Changed
- Renamed AAP package/bundle `autodotes_policy` → `aap` (`policies/aap/`, `tests/data/aap/`, Rego `package aap`, query paths `data.aap.*`).
- Renamed HCP Terraform package/bundle `terraform_policy` → `terraform` (`policies/terraform/`, `tests/data/terraform/`, Rego `package terraform`, query `data.terraform.deny`).
- Published bundle artifacts now use `<name>.rego.tar.gz` (was `<name>.bundle.tar.gz`); CI and registry index updated accordingly.
- OPA polling config now loads `bundles.aap` from `bundles/aap.rego.tar.gz` (`config.yaml`, `k8s/base/config.example.yaml`, `k8s/base/external-secret.yaml`).
- Docs, Regal except-paths, and Cursor skills/rules updated for the new package and artifact names.

## 2026-11-22 — Add HCP Terraform zero-trust policy bundle

### Added
- `policies/terraform/`: new OPA bundle for HCP Terraform plan evaluation (`input.plan` / `input.run`) with query `data.terraform.deny`.
- Domain policies: AWS network (open SG CIDRs, public EC2 IPs, EBS encryption), AWS IAM/S3 (wildcard Action/Resource, public access blocks/ACLs), and comparable Azure network (NSG inbound, public IPs, managed disk encryption) and identity/storage (role `*` actions, public storage access) checks.
- `policies/terraform/validators/plan_validators.rego`: shared plan helpers (`managed_creates_or_updates`, policy-document parsing, Azure disk encryption).
- `policies/terraform/tests/` and `tests/data/terraform/payloads/`: unit tests and HCP-shaped plan/run fixtures.

### Changed
- `.regal/config.yaml`: excepted `data.terraform.payloads.**` from `unresolved-reference` (loaded at test time from `tests/data/`).

## 2026-11-22 — Ignore draft markdown files locally

### Changed
- `.gitignore`: ignore `*.draft.md` so local draft notes stay out of the repo.

## 2026-11-16 — Parse job failure fields from ujt_content JSON

### Changed
- `policies/aap/job_failure_notification.rego`: notification fields (`job_link`, `notification_recipients`, `playbook_path`, `playbook_url`, `root_cause`, `suggested_fix`, `task_path`) are now read from a top-level `extra_vars.ujt_content` JSON object string instead of flat `extra_vars` keys. Missing, invalid, or non-object `ujt_content` is rejected.
- `tests/data/aap/payloads/job_failure_notification.json`: all scenarios wrap those fields in an `ujt_content` string.

### Added
- `policies/aap/tests/job_failure_notification_test.rego`: `test_job_failure_notification_denies_invalid_ujt_content` covering a non-JSON `ujt_content` payload.

## 2026-11-04 — Document JWT verification in system.authz

### Changed
- `docs/opa-authentication.md`: `--authentication=token` only copies the raw bearer token into `input.identity`. Signature and audience checks happen in `system.authz` with `io.jwt.decode_verify` and `data.system.jwt_cert`. Vault path, 401 denials, and key rotation now follow the mounted `data.json` instead of a config `keys:` block.
- `k8s/base/config.example.yaml`: points at the example data document for the JWT cert shape.

### Added
- `k8s/base/rego/system/data.example.json`: example `{"system":{"jwt_cert":...}}` document. Not wired into kustomization or the deployment.

## 2026-11-03 — Verify inbound JWTs with mounted public key

### Changed
- `k8s/base/external-secret.yaml`: removed unused config `keys:` block; the Vault public key is now rendered as `data.json` (`data.system.jwt_cert`) via `dict | toJson` for Rego JWT verification.
- `k8s/base/deployment.yaml`: projects `opa-authz` ConfigMap plus `opa-config` `data.json` into `/etc/opa/authz`, loads that directory, and mounts only `config.yaml` from the Secret for OPA config.
- `k8s/base/rego/system/authz.rego`: `authn` now passes `data.system.jwt_cert` as `cert` to `io.jwt.decode_verify` so signature and audience are both checked.
- `k8s/base/config.example.yaml`: dropped the misleading `keys:` example; documented that the JWT cert lives in Secret `data.json`, not OPA config.
- `.regal/config.yaml`: excepted `data.system.jwt_cert` from `unresolved-reference` (injected at deploy time).

## 2026-11-03 — Verify JWT audience in OPA authz

### Changed
- `k8s/base/rego/system/authz.rego`: authenticated routes now require a valid bearer JWT with audience `opa.autodotes.com` via a shared `authn` helper (`io.jwt.decode_verify`), instead of only checking that `input.identity` is set.
- `k8s/base/config.yaml` renamed to `config.example.yaml` so local/deploy config is not committed as a tracked secret source.

## 2026-10-31 — Fix false positive in unsafe HTML validator

### Fixed
- `policies/aap/validators/format_validators.rego`: added a word boundary (`\b`) to the `on[a-zA-Z]+\s*=` pattern to prevent false positives for strings like `month=` or `salon=` while still catching actual inline JS event handlers like `onclick=` or `onerror=`.

### Added
- `policies/aap/tests/job_failure_notification_test.rego`: regression test case `test_job_failure_notification_allows_safe_html_with_on_substring`.
- `tests/data/aap/payloads/job_failure_notification.json`: new `safe_html_with_on_substring` payload containing `month=` to verify the fix.

## 2026-10-21 — Fix Regal linting errors for test subdirectories

### Changed
- `.regal/config.yaml`: configured `directory-package-mismatch` to ignore `**/tests/*.rego` files. This allows the `_test` package suffix to exist in a `tests/` subdirectory without triggering lint violations, while maintaining enforcement for root-level and validator packages.

## 2026-10-21 — Implement Rego minification in bundle workflow

### Added
- `scripts/minify_rego.sh`: a new shell script that strips comments, blank lines, and trailing whitespace from Rego files while preserving semantically significant OPA `# METADATA` blocks.

### Changed
- `.github/workflows/bundle.yaml`: added a minification step that runs before bundling, reducing bundle sizes by ~50% (measured 20KB down to 9KB for `aap`).
- `.github/workflows/bundle.yaml`: added a structural validation step (`opa check --strict`) to ensure minification does not break Rego syntax.

## 2026-10-21 — Refactor policy package structure into validators and tests subdirectories

### Changed
- Policy package layout refactored: moved validator logic to a `validators/` subdirectory and unit test logic to a `tests/` subdirectory within each bundle directory.
- Shared validators now reside in a `<package>.validators` sub-namespace (e.g., `aap.validators`), requiring explicit imports in policy files.
- `.github/workflows/bundle.yaml`: updated `opa build` to explicitly ignore the new `tests/` subdirectories.
- `.cursor/rules/policy-validator-functions.mdc` and `.cursor/skills/create-policy/SKILL.md` updated to enforce and scaffold the new directory layout and import pattern.
- `README.md` and `tests/README.md` updated to reflect the new project structure.
- `.regal/config.yaml`: disabled `directory-package-mismatch` to support the `tests/` subdirectory convention.
- All Rego files auto-formatted with `opa fmt`.

## 2026-10-21 — Add job failure notification policy and refactor shared validators

### Added
- `policies/aap/job_failure_notification.rego`: a new policy ensuring job failure notifications carry valid email recipients, a required RITM ticket, and no forbidden HTML tags in the message body.
- `policies/aap/format_validators.rego`: shared validation logic for email addresses, HTML tags, and other generic string formats.
- `.cursor/rules/policy-validator-functions.mdc`: a new project rule enforcing that shared validator functions live in `*_validators.rego` files rather than being defined inline.
- `.cursor/skills/create-policy/SKILL.md`: a new Cursor skill for scaffolding new OPA policies following the project's directory structure and naming conventions.

### Changed
- `policies/aap/ritm_helpers.rego` has been renamed to `ritm_validators.rego` to match the new naming convention for shared validator logic.
- `policies/aap/disk_expansion.rego` and `restart_service.rego` updated to reference the new `ritm_validators.rego` location.
- `registry/generate_index.py`: the bundle registry now excludes `*_validators.rego` files (instead of `*_helpers.rego`) from the per-bundle policy list.

## 2026-10-15 — Refine bundle registry detail rows and add site link to README

### Added
- `README.md`: bundle registry link (`zjleblanc.github.io/autodotes-policy`) added below the CI badge for quick access.

### Changed
- `registry/generate_index.py`: helper files (`*_helpers.rego`) are now excluded from the per-bundle policy list shown in expanded detail rows.
- `registry/generate_index.py`: rule names in expanded detail rows are displayed without the `.rego` extension.

## 2026-10-07 — Scope OPA bundles and fix deployment spec

### Added
- `policies/aap/.manifest`: scopes the `aap` bundle to its own root, preventing it from clobbering the `system.authz` policy and causing `500 Internal Server Error` on health checks.
- `.cursor/rules/policy-bundle-manifest.mdc`: a new Cursor rule ensuring all future policy directories include a `.manifest` to prevent root-clobbering bugs.

### Fixed
- `k8s/base/deployment.yaml`: moved `revisionHistoryLimit` to the correct `spec.revisionHistoryLimit` location.

## 2026-10-07 — Fix OPA health checks and structured authz response

### Fixed
- `k8s/base/rego/system/authz.rego`: restored the structured `{"allow": true/false}` response format for the `system.authz` policy. Newer OPA versions (like 1.21.1) return a `500 Internal Server Error` when `--authorization=basic` is enabled if the policy returns a simple boolean instead of the expected object.
- `k8s/base/external-secret.yaml`: fixed RSA public key templating by using a block scalar and `indent` function, ensuring multiline PEM keys are correctly formatted in the generated `opa-config` Secret. This resolves `500 Internal Server Error` responses when OPA attempts to load an invalid key.

## 2026-10-07 — Fix Kustomize ComparisonError for OPA authz policy

### Fixed
- `k8s/base/kustomization.yaml` failed to generate manifests in CI (`ComparisonError`) because `policies/system/authz.rego` was outside the Kustomize root; moved the policy to `k8s/base/rego/system/authz.rego` and updated all documentation and manifest references to resolve the load restriction.

## 2026-10-07 — Add bearer token authentication for the OPA API

### Added
- `k8s/base/external-secret.yaml`: an `ExternalSecret` that reads an RSA public key from a `vault-backend` `ClusterSecretStore` and renders the OPA bundle/polling config plus a `keys` block into the `opa-config` Secret.
- `k8s/base/rego/system/authz.rego`: a `system.authz` policy, loaded locally by OPA, that default-denies and only allows authenticated `POST /v1/data/*` (policy evaluation) and `GET /v1/status` (monitoring).
- `docs/opa-authentication.md`: a step-by-step guide covering PKI setup, Vault integration, how the OPA config/deployment/authz policy fit together, minting an RS256 JWT for AAP, key rotation/revocation, and troubleshooting.
- `.gitignore` now excludes `*.pem`, `*.key`, and `*.pub` so key material generated while following the new docs can't be committed accidentally.

### Changed
- `k8s/base/deployment.yaml` runs OPA with `--authentication=token --authorization=basic`, mounts the new `authz.rego` ConfigMap at `/etc/opa/authz`, and mounts `opa-config` as a `Secret` instead of a `ConfigMap` since it now carries the JWT verification key.
- `k8s/base/kustomization.yaml`'s `configMapGenerator` now builds `opa-authz` from `k8s/base/rego/system/authz.rego` and adds `external-secret.yaml` to its resources; the `opa-config` Secret is managed by the `ExternalSecret` instead.
- `k8s/base/config.yaml` is kept only as a non-secret reference copy of the live config now templated inside `external-secret.yaml`.
- README's Security section, Prerequisites, and Configuration instructions now point to `docs/opa-authentication.md` and reflect the Secret-based `opa-config` and new `opa-authz` ConfigMap.

## 2026-10-07 — Configure production TLS and OpenShift Route

### Added
- An OpenShift Route manifest (`k8s/base/route.yaml`) for `opa.autodotes.com` with TLS passthrough.

### Changed
- The OPA certificate now uses the `letsencrypt-prod` cluster issuer and the public `opa.autodotes.com` DNS name.
- `k8s/base/kustomization.yaml` includes the new Route resource.

## 2026-10-07 — Fix OPA pod CrashLoopBackOff due to invalid TLS flag

### Fixed
- Updated the OPA deployment to use `--tls-private-key-file` instead of the deprecated/removed `--tls-key-file` flag, resolving a `CrashLoopBackOff` issue in newer OPA versions.

## 2026-10-06 — Adopt Kustomize overlays pattern for OPA server manifests

### Added
- A `k8s/overlays/default/` directory to hold environment-specific configuration, starting with the `opa` namespace.

### Changed
- The Kubernetes manifests now follow the Kustomize overlays pattern, separating common base resources from environment overrides.
- `k8s/base/kustomization.yaml` no longer hardcodes a namespace, making the base manifests environment-agnostic.
- The README reflects the new structure and updates the deployment instructions to use the `default` overlay.

## 2026-10-06 — Add OPA unit tests and Ansible Automation Platform integration docs

### Added
- OPA unit tests (`*_test.rego`) for all three policies, backed by full-schema example payloads under `tests/data/aap/payloads/` that mirror the real Ansible Automation Platform (AAP) policy-enforcement input.
- `tests/README.md` documenting the test data layout, how to run and filter tests, and how to contribute new test cases.
- An `opa-test` pre-commit hook and a "Run unit tests" CI step, so a failing test blocks both local commits and the bundle build.
- README `Testing` and `Integrations` (Ansible Automation Platform) sections, including the AAP input/output payload schema and links to the official Red Hat docs.

### Changed
- The bundle workflow's build step now passes `--ignore '*_test.rego'` to `opa build` so test files never ship in production bundles, and its push trigger now also watches `tests/**`.
- `.regal/config.yaml` excepts `data.aap.payloads.**` from the `unresolved-reference` rule, since Regal doesn't resolve data-file references.

## 2026-10-06 — Extract the Pages index generator into `registry/`

### Added
- A `registry/` directory with `generate_index.py`, `template.html`, and an `assets/` folder holding the OPA icon and the home/download icons as standalone PNG/SVG files, replacing a ~260-line inline Python heredoc in the bundle workflow.

### Changed
- The bundle workflow's "Write Pages index" step now just runs `python3 registry/generate_index.py`, and the push trigger also watches `registry/**`.
- README documents the new `registry/` layout.

## 2026-10-06 — Add pre-commit hooks and CI Rego linting

### Added
- A `.pre-commit-config.yaml` with hooks for file hygiene (pre-commit-hooks), secret scanning (gitleaks), Rego linting (Regal), and Rego syntax/formatting checks (`opa check --strict`, `opa fmt --fail`).
- A `.regal/config.yaml` carrying Regal's default rule set, ready for future per-rule customization.

### Changed
- The bundle workflow now runs `opa check --strict` and `regal lint` against all policies before building bundles.
- The README documents how to install and run the pre-commit hooks locally.

## 2026-10-06 — Publish a dark bundle index on GitHub Pages

### Added
- The bundle workflow writes a GitHub Pages index that lists each published bundle in a dark striped table, colored from the OPA logo. Each row shows the bundle name with the OPA icon, its size, a last-modified time in the browser’s local timezone, and a download link. A breadcrumb uses a home icon for the repo and a bundles segment.

### Changed
- Unchanged bundles copied from Pages keep the remote file time, so the index last-modified column reflects when that bundle was last published.

## 2026-10-06 — Rebuild only changed OPA bundles

### Changed
- The bundle workflow rebuilds only policy directories that changed in a push to `main`. A manual run, or a change to the workflow itself, still rebuilds every bundle. Unchanged bundles are copied from the published GitHub Pages site, and a failed fetch falls back to a local build.
- README section dividers were removed so the docs read as continuous sections.

## 2026-10-06 — Initialize the GitOps OPA policy repository

### Added
- Rego policies for the Autodotes environment: a default-deny rule, a production database-maintenance check that requires a `CHG-` ticket, and Terraform web-deploy checks that allow only known extra vars and VM sizes.
- A Kustomize base that deploys the OPA server on Kubernetes or MicroShift, with cert-manager TLS and polling of bundles published to GitHub Pages.
- A GitHub Actions workflow that builds one OPA bundle per directory under `policies/` and publishes it to GitHub Pages on push to `main`.
- Project README and MIT license.
