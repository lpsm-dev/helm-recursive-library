# Contributing to helm-recursive-library

Add a consumer example for new values. Check the rendered manifests with omitted, false and true options when changing defaults.

## Local checks

Use Helm and Bash, actionlint, Task v3, Lefthook v2 and Gitleaks v8.30 or newer. For Git hooks, install Python 3. Review [the hook setup guide](.lefthook/README.md) and [the configuration](lefthook.yml) before running `task hooks`. If you already manage Git hooks, check your existing setup first. Running `task check` manually does not require hook installation.

| Command | When to use it |
| --- | --- |
| `task hooks` | Install the repository hooks once per checkout |
| `task staged` | Before committing, check staged whitespace and scan the index for secrets |
| `task test` | Lint and render a temporary copy of the example with token mounts disabled and enabled. No cluster is required. |
| `task check` | Before pushing, check unstaged whitespace, staged changes and project tests. Independent checks run together. |

The staged scan covers only the index. Review the full diff before opening a pull request.

## Verify the values contract

Use [the consumer values](test/chart/values.yaml) and [the chart check](scripts/check-chart.sh) together. The script checks the rendered Pod spec for each Deployment.

| Value of `serviceAccount.automountServiceAccountToken` | Expected output |
| --- | --- |
| `false` | The field is present and false |
| `true` | The field is present and true |
| `null` | The field is absent |

For a new option, include a case that leaves it out. A consumer upgrading without a values change should be able to identify any difference in the rendered output.

## Pull requests

1. Branch from the latest main. Keep each change focused.
2. Use a Conventional Commit subject such as `docs: clarify local setup`.
3. Include the motivation, expected behavior, checks run and any untested paths. Use sanitized examples.
4. Request review before merging. English and Portuguese contributions are welcome.

## Security reports

Use the repository’s [private reporting page](https://github.com/lpsm-dev/helm-recursive-library/security/advisories/new) if enabled. Otherwise ask the maintainer for a private channel without posting sensitive details. If a credential was exposed, revoke it before sharing a redacted report.
