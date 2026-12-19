#!/usr/bin/env bash
set -euo pipefail
# Build the local dependency in a disposable copy, preserving any developer charts.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/test"
cp -R library "$tmp/"
cp -R test/chart "$tmp/test/"
cd "$tmp/test/chart"
helm dependency build --skip-refresh .
helm lint .
helm template example . --kube-version 1.31.0 > "$tmp/rendered"
deployments=$(grep -c '^kind: Deployment$' "$tmp/rendered")
test "$deployments" -gt 0
test "$(grep -c 'automountServiceAccountToken: false' "$tmp/rendered")" -eq "$deployments"
grep -q '^apiVersion: policy/v1$' "$tmp/rendered"
helm template example . --set serviceAccount.automountServiceAccountToken=true > "$tmp/opt-in"
test "$(grep -c 'automountServiceAccountToken: true' "$tmp/opt-in")" -eq "$deployments"
helm template example . --set serviceAccount.automountServiceAccountToken=null > "$tmp/omitted"
if grep -q 'automountServiceAccountToken:' "$tmp/omitted"; then
  echo "Omitted flag should inherit the cluster default" >&2
  exit 1
fi
echo "Verified $deployments deployments with and without token mounts"
