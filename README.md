<!-- BEGIN_DOCS -->
<a name="readme-top"></a>

# Helm recursive library

Render multiple applications from a single values file using shared Kubernetes templates.

<!-- START_TABLE_OF_CONTENTS -->

1\. [Helm recursive library](#helm-recursive-library)<br>
&nbsp;&nbsp;&nbsp;1\.1. [1. Render the example](#1-render-the-example)<br>
&nbsp;&nbsp;&nbsp;1\.2. [2. Check the rendered output](#2-check-the-rendered-output)<br>
&nbsp;&nbsp;&nbsp;1\.3. [3. Local development](#3-local-development)<br>

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- END_TABLE_OF_CONTENTS -->

## 1. Render the example

The [consumer chart](test/chart/Chart.yaml) references the [library](library) through `file://../../library`. Each application in [values.yaml](test/chart/values.yaml) produces its own Deployment, Service and disruption budget.

```sh
helm dependency build test/chart --skip-refresh
helm template example test/chart --show-only templates/deployment.yaml
```

The example sets `serviceAccount.automountServiceAccountToken` to `false`. Enable it only for workloads that need Kubernetes API access. Leaving the key unset preserves cluster defaults. Treat rendered Secret manifests as sensitive.

## 2. Check the rendered output

The sample includes `auth` and `auth-sms` as separate applications. To inspect the documents for one template without printing entire manifests, run this after the dependency build above.

```sh
helm template example test/chart --show-only templates/deployment.yaml | grep '^kind: Deployment$'
```

Expect one line per application. For a clean-room check, run `bash scripts/check-chart.sh` instead. It copies the chart into a temporary directory and reports the number of deployments it verified.

## 3. Local development

Install Helm and Bash, [Task](https://taskfile.dev/), [Lefthook](https://lefthook.dev/), [Gitleaks](https://github.com/gitleaks/gitleaks) and [actionlint](https://github.com/rhysd/actionlint). For Git hooks, also install Python 3 as described in the [hook setup guide](.lefthook/README.md).

```sh
task hooks
task check
```

Lint and render a temporary copy of the example with token mounts disabled and enabled. No cluster is required. See the [contribution guide](CONTRIBUTING.md) for details.

[Library reference](library/README.md) · [Earlier tooling notes](https://github.com/lpsm-dev/helm-recursive-library/blob/82be8b3fe9710fbb66b20d7a5d1a906d145a244a/README.md)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- END_DOCS -->
