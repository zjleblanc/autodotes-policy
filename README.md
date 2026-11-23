# autodotes-policy 📋

> GitOps-driven policy enforcement for Ansible Automation Platform, powered by Open Policy Agent.

Write a Rego rule, push to `main`, and your policy is live — no manual deploys, no pod restarts.

![Build and Publish OPA Bundle](https://github.com/zjleblanc/autodotes-policy/actions/workflows/bundle.yaml/badge.svg)

**Bundle registry:** [zjleblanc.github.io/autodotes-policy](https://zjleblanc.github.io/autodotes-policy)

## Table of Contents

- [About](#about)
- [Features](#features)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Configuration](#configuration)
- [Testing](#testing)
- [Security](#security)
- [How to Contribute](#how-to-contribute)
- [License](#license)



## About

**autodotes-policy** is a GitOps repository that manages [Open Policy Agent](https://www.openpolicyagent.org/) (OPA) policies for the Autodotes environment. It gives you a single source of truth for all your authorization rules: policies live in this repo as human-readable [Rego](https://www.openpolicyagent.org/docs/latest/policy-language/) files, a GitHub Actions workflow automatically builds and publishes them as OPA bundles, and a running OPA server hot-reloads them — no manual steps required.

## Features


| Feature                            | Description                                                                                                                |
| ---------------------------------- | -------------------------------------------------------------------------------------------------------------------------- |
| 🔄 **Automated bundle publishing** | GitHub Actions builds an OPA bundle for every policy folder on every push to `main`                                        |
| 🔥 **Hot reload**                  | The OPA server polls GitHub Pages on a configurable interval and reloads policies in-place — zero downtime, no pod restart |
| 📦 **Multi-bundle support**        | Each subdirectory under `policies/` becomes its own independently versioned bundle                                         |
| 🔒 **TLS out of the box**          | The OPA server is exposed over HTTPS via cert-manager and Let's Encrypt                                                    |
| ☸️ **Kubernetes-native**           | Deployable to any Kubernetes cluster (or MicroShift) using a single Kustomize command                                      |
| ➕ **Extensible**                   | Add a new policy set by creating a new folder — the CI pipeline discovers it automatically                                 |




## Architecture

Here's how a policy change flows from your editor all the way to enforcement:

```mermaid
flowchart LR
    A[👩‍💻 Edit .rego file\nand push to main] --> B[GitHub Actions\nopa build per bundle]
    B --> C[GitHub Pages\nbundles/*.rego.tar.gz]
    C -->|HTTPS polling\nconfigurable interval| D[OPA Server\non MicroShift]
    D -->|Policy enforced| E[🛡️ Ansible / API callers]
```



> The OPA server polls each bundle URL on an interval. When a new bundle is available it's applied instantly — **no ConfigMap changes, no rolling restarts**.



## Project Structure

```mermaid
flowchart TD
    root@{ shape: rounded, label: "autodotes_policy" }
    root -->policies[policies]
    root --> tests[tests/data]
    root --> registry[registry]

    policies --> aap["aap"]
    policies --> tf["terraform"]
    aap -.- rego@{ shape: docs, label: "*.rego" }
    tf -.- rego

    tests -.- testdata@{ shape: docs, label: "{package}/payloads" }

    registry --> site@{ shape: lin-rect, label: "generate_index" }

    linkStyle default stroke:#00A9E0,stroke-width:2px;

    classDef opa fill:#1F2628,stroke:#7D9199,stroke-width:2px,color:#F1F3F4;
    classDef tests fill:#1F2628,stroke:#3d7317,stroke-width:2px,color:#e9f7df;
    classDef reg fill:#1F2628,stroke:#5e40be,stroke-width:2px,color:#ece6ff;

    class root,policies,aap,tf,rego opa;
    class tests,testdata tests;
    class registry,site reg;
```

Each subdirectory under `policies/` is an independently versioned OPA bundle — see [`policies/aap/`](policies/aap/) and [`policies/terraform/`](policies/terraform/) for integration details. Adding a new bundle is creating a new folder; the workflow discovers it on the next push.

## Getting Started



### Prerequisites

Before deploying, make sure you have:

- A Kubernetes (or MicroShift) cluster with `kubectl` or `oc` access
- [cert-manager](https://cert-manager.io/docs/installation/) installed on the cluster
- A `letsencrypt` `ClusterIssuer` that can issue certificates for `opa.autodotes.com`
- DNS for `opa.autodotes.com` pointing at your cluster
- GitHub Pages enabled on this repo (**Settings → Pages → Source: GitHub Actions**)
- [external-secrets](https://external-secrets.io/latest/introduction/getting-started/) installed on the cluster, with a `ClusterSecretStore` named `vault-backend` that can read the Vault path holding the OPA JWT verification key (see [`docs/opa-authentication.md`](docs/opa-authentication.md))



### Deploy the OPA server

```sh
# Using OpenShift CLI
kubectl kustomize k8s/overlays/default | oc apply -f -

# Using plain kubectl
kubectl kustomize k8s/overlays/default | kubectl apply -f -
```

This creates the `opa` namespace (as defined in the overlay) and deploys:

- The OPA server `Deployment`
- A `ClusterIP` Service on port `8443`
- A cert-manager `Certificate` for `opa.autodotes.com`
- The `opa-authz` ConfigMap with the server's `system.authz` policy
- An `ExternalSecret` that renders the `opa-config` Secret (bundle polling configuration plus the JWT verification key pulled from Vault)



### Verify it's running

```sh
# Check pods, service, and certificate status
kubectl -n opa get pods,svc,certificate

# Tail the OPA server logs
kubectl -n opa logs deploy/opa
```

Once the pod is `Running` and the certificate shows `Ready: True`, OPA is reachable at:

- **Inside the cluster:** `https://opa.opa.svc:8443`
- **Externally (if routed):** `https://opa.autodotes.com`

Confirm the policy bundle loaded by checking the logs or calling `GET /v1/status` on the OPA API.

## Configuration



### Adding a new policy bundle

1. Create a new subdirectory under `policies/` — the folder name becomes the bundle name.
  ```
    policies/my_new_policy/
    └── rules.rego
  ```
2. Push to `main`. The CI workflow builds and publishes the bundle automatically.
3. Tell OPA to load it by adding a matching entry under `bundles:` in the config template inside `[k8s/base/external-secret.yaml](k8s/base/external-secret.yaml)` (and mirror the change in `[k8s/base/config.yaml](k8s/base/config.yaml)`, which is kept only as a non-secret reference copy — see [`docs/opa-authentication.md`](docs/opa-authentication.md)).



### Bundle polling interval

Edit the `bundles:` block inside the config template in `[k8s/base/external-secret.yaml](k8s/base/external-secret.yaml)` to adjust how frequently OPA checks for policy updates (and mirror the change in `[k8s/base/config.yaml](k8s/base/config.yaml)` for reference):

```yaml
bundles:
  aap:
    polling:
      min_delay_seconds: 30
      max_delay_seconds: 120
```



### Updating an existing policy

Simply edit the `.rego` files under `policies/<name>/` and push to `main`. No changes to `k8s/` are needed — OPA picks up the new bundle on the next poll cycle.

## Testing

Every policy ships with OPA unit tests (`*_test.rego`) backed by realistic example payloads under `[tests/data/](tests/data/)`. Run the full suite locally with:

```sh
opa test policies/ tests/data/ -v
```

The same command runs automatically in CI (see `[.github/workflows/bundle.yaml](.github/workflows/bundle.yaml)`) and as a pre-commit hook, so a broken test blocks both a local commit and the bundle build. See `[tests/README.md](tests/README.md)` for the full testing guide, including the data layout and how to add new test cases.

## Security

- **TLS everywhere** — the OPA server only accepts connections over HTTPS (port `8443`). Certificates are automatically provisioned and renewed by cert-manager.
- **Bearer token authentication** — every OPA API call (except `/health`) must present a valid `Authorization: Bearer <jwt>` header, verified against an RS256 key pair sourced from Vault. Full setup (PKI, Vault integration, OPA configuration, JWT minting, rotation) is documented in [`docs/opa-authentication.md`](docs/opa-authentication.md).
- **Least-privilege CI** — the GitHub Actions workflow requests only `pages: write` and `id-token: write`; all other permissions are read-only.
- **Default-deny posture** — the `deny.rego` rule blocks all job execution unless an explicit allow rule overrides it, following a safe-by-default approach. The server's own `system.authz` policy ([`k8s/base/rego/system/authz.rego`](k8s/base/rego/system/authz.rego)) follows the same default-deny model: it only allows `POST /v1/data/*` (policy evaluation) and `GET /v1/status` for authenticated callers, denying everything else.
- **No secrets in repo** — TLS key material is managed entirely by cert-manager and mounted into the pod at runtime. The bearer-token verification key is sourced from HashiCorp Vault via an `ExternalSecret` ([`k8s/base/external-secret.yaml`](k8s/base/external-secret.yaml)) rather than being stored in this repository.



## How to Contribute

Contributions are welcome! Here's how to get started:

1. **Fork** this repository and create a feature branch off `main`.
2. **Add or edit** Rego policies under `policies/`.
3. **Add or update unit tests** for your policy and, if needed, the example payloads it consumes — see [Testing](#testing) and `[tests/README.md](tests/README.md)`.
4. **Test your policies locally** using the [OPA CLI](https://www.openpolicyagent.org/docs/latest/#running-opa):
  ```sh
    # Run the unit test suite
    opa test policies/ tests/data/ -v

    # Evaluate a policy against an ad-hoc input
    opa eval -b policies/aap -d input.json 'data.aap'
  ```
5. **Open a pull request** — the CI workflow will lint, run unit tests, and validate the bundle build automatically.

Please keep policy changes focused and include a short description in your PR of what the rule enforces and why.

### Pre-commit hooks

This repo ships a `[.pre-commit-config.yaml](.pre-commit-config.yaml)` that catches common issues before they reach CI:


| Hook                                                       | Purpose                                                                             |
| ---------------------------------------------------------- | ----------------------------------------------------------------------------------- |
| `pre-commit-hooks`                                         | Trailing whitespace, EOF newlines, YAML syntax, large files, merge conflict markers |
| `[gitleaks](https://github.com/gitleaks/gitleaks)`         | Scans staged changes for hardcoded secrets                                          |
| `[regal-lint](https://github.com/open-policy-agent/regal)` | Lints Rego style and best practices                                                 |
| `opa-check`                                                | Runs `opa check --strict` for Rego syntax/strict-mode errors                        |
| `opa-fmt`                                                  | Runs `opa fmt --fail` to enforce consistent Rego formatting                         |
| `opa-test`                                                 | Runs `opa test` against the example payloads in `[tests/data/](tests/data/)`        |


Setup (one-time, per clone) — requires `[pre-commit](https://pre-commit.com/)` and the `[opa](https://www.openpolicyagent.org/docs/latest/#running-opa)` CLI on your `PATH`:

```sh
pip install pre-commit
pre-commit install
```

Hooks run automatically on `git commit`. To run them against all files on demand:

```sh
pre-commit run --all-files
```



## License

This project is open source. See [LICENSE](LICENSE) for details.
