#!/usr/bin/env bash
set -euo pipefail

# A clean index must not hide a finding in an earlier commit.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp Taskfile.yaml "$tmp/"
cd "$tmp"
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
git init -q
git config user.name 'Test'
git config user.email 'test@example.invalid'
mkdir -p .github/config
cat > .github/config/.gitleaks.toml <<'RULES'
[[rules]]
id = "fixture"
description = "Non-secret marker for the test repository"
regex = '''helm-test-marker-[0-9]{4}'''
RULES

echo clean > sample.txt
git add sample.txt
git commit -qm 'initial sample'
task secret-detection >/dev/null
printf 'helm-test-marker-%s\n' 1234 > sample.txt
git commit -qam 'add test marker'
echo clean > sample.txt
git commit -qam 'remove test marker'

status=0
task --exit-code secret-detection >/dev/null 2>&1 || status=$?
if [[ "$status" != 17 ]]; then
  echo 'Expected Gitleaks to block a committed marker using the repository rules.' >&2
  exit 1
fi
