#!/usr/bin/env bash
set -euo pipefail

hook="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/validate-verification-bash.sh"

payload() {
  jq -nc --arg command "$1" '{tool_input: {command: $command}}'
}

expect_allow() {
  local role="$1" command="$2" output
  output="$(payload "$command" | "$hook" "$role")"
  jq -e '.hookSpecificOutput.permissionDecision == "allow"' <<<"$output" >/dev/null
}

expect_deny() {
  local role="$1" command="$2" status
  set +e
  payload "$command" | "$hook" "$role" >/dev/null 2>&1
  status="$?"
  set -e
  [ "$status" -eq 2 ] || {
    printf 'Expected deny for %s: %s (status %s)\n' "$role" "$command" "$status" >&2
    exit 1
  }
}

expect_allow reviewer "git status --short"
expect_allow reviewer "git -C /tmp/review diff --stat"
expect_allow reviewer "rg -n contract src | head -20"
expect_allow reviewer "sed -n '1,20p' src/file.py"
expect_allow reviewer "cd /tmp/review && git diff | sed -n '1,20p'"
expect_allow reviewer "cd /tmp/review && uv run pytest tests/test_contract.py -q"
expect_allow qa "cd /tmp/review && uv run pytest tests/test_contract.py -q"
expect_allow reviewer "pnpm run build"
expect_allow reviewer "make verify-local-full"
expect_allow reviewer "pnpm exec vitest run src/contract.test.ts"
expect_allow triager "gh issue list --limit 20"

expect_deny reviewer "git checkout main"
expect_deny reviewer "git diff --output=/tmp/review.diff"
expect_deny reviewer "rg --pre cat contract src"
expect_deny reviewer "sed -n '1,20p' src/file.py -i"
expect_deny reviewer "pytest > result.txt"
expect_deny reviewer "cd /tmp/review && pytest && rm result.txt"
expect_deny reviewer "python -c 'open(\"x\", \"w\")'"
expect_deny reviewer "pnpm install"
expect_deny reviewer "docker ps"
expect_deny qa "git checkout main"
expect_deny triager "pytest"

printf 'validate-verification-bash: PASS\n'
