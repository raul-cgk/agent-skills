#!/usr/bin/env bash
set -euo pipefail
shopt -s extglob

role="${1:-}"
input="$(cat)"
command="$(jq -r '.tool_input.command // empty' <<<"$input")"
backtick=$'\x60'

deny() {
  printf 'Blocked for %s: command is outside the approved verification command policy.\n' "$role" >&2
  exit 2
}

allow() {
  jq -n --arg reason "Approved $role read or verification command" '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "allow",
      permissionDecisionReason: $reason
    }
  }'
  exit 0
}

trim() {
  REPLY="${1##+([[:space:]])}"
  REPLY="${REPLY%%+([[:space:]])}"
}

is_git_read() {
  local part="$1"
  [[ ! "$part" =~ (^|[[:space:]])--(output|ext-diff|textconv|open-files-in-pager|web)(=|[[:space:]]|$) ]] || return 1
  [[ "$part" =~ ^git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+(status|diff|log|show|blame|grep|ls-tree|rev-parse|merge-base|name-rev)([[:space:]].*)?$ ]]
}

is_common_read() {
  local part="$1"

  [[ ! "$part" =~ (^|[[:space:]])--pre(=|[[:space:]]|$) ]] || return 1
  [[ ! "$part" =~ (^|[[:space:]])(-o|--output)(=|[[:space:]]|$) ]] || return 1

  case "$part" in
    "pwd"|"ls"|"ls "*|"rg"|"rg "*|"grep"|"grep "*|\
    "head"|"head "*|"tail"|"tail "*|"wc"|"wc "*|\
    "cut"|"cut "*|"tr"|"tr "*|"sort"|"sort "*|"jq"|"jq "*)
      return 0
      ;;
  esac

  [[ "$part" != *" -i"* && "$part" != *" --in-place"* ]] || return 1
  [[ "$part" =~ ^sed[[:space:]]+-n[[:space:]]+[\"\']?[0-9]+(,[0-9]+)?p[\"\']?([[:space:]]+[^[:space:]].*)?$ ]] && return 0
  is_git_read "$part" && return 0
  [[ "$part" =~ ^gh[[:space:]]+(issue[[:space:]]+view|pr[[:space:]]+(view|diff|checks)|repo[[:space:]]+view|run[[:space:]]+view)([[:space:]].*)?$ ]]
}

is_triage_read() {
  local part="$1"
  [[ "$part" =~ ^gh[[:space:]]+(issue|pr|repo)[[:space:]]+list([[:space:]].*)?$ ]]
}

is_verification() {
  local part="$1"

  case "$part" in
    "pytest"|"pytest "*|"python -m pytest"|"python -m pytest "*|\
    "python3 -m pytest"|"python3 -m pytest "*|\
    "ruff check"|"ruff check "*|"mypy"|"mypy "*|"pyright"|"pyright "*|\
    "uv run pytest"|"uv run pytest "*|"uv run ruff check"|"uv run ruff check "*|\
    "uv run mypy"|"uv run mypy "*|"uv run pyright"|"uv run pyright "*|\
    "node --test"|"node --test "*|"cargo test"|"cargo test "*|\
    "cargo check"|"cargo check "*|"cargo build"|"cargo build "*|\
    "cargo clippy"|"cargo clippy "*|\
    "go test"|"go test "*)
      return 0
      ;;
  esac

  [[ "$part" =~ ^(pnpm|npm|yarn|bun)[[:space:]]+((test|check|lint|typecheck|verify|build)(:[A-Za-z0-9:_-]+)?|run[[:space:]]+(test|check|lint|typecheck|verify|build)(:[A-Za-z0-9:_-]+)?)([[:space:]].*)?$ ]] && return 0
  [[ "$part" =~ ^pnpm[[:space:]]+exec[[:space:]]+(vitest|jest|eslint|tsc)([[:space:]].*)?$ ]] && return 0
  [[ "$part" =~ ^make[[:space:]]+(test|check|lint|typecheck|verify|build)([-_:][A-Za-z0-9_-]+)?([[:space:]].*)?$ ]]
}

case "$role" in
  reviewer|qa|triager) ;;
  *) deny ;;
esac

[ -n "$command" ] || deny

# Allow simple pipelines and a leading cd PATH &&; reject other shell execution.
[[ "$command" != *$'\n'* ]] || deny
[[ "$command" != *";"* && "$command" != *"<"* && "$command" != *">"* ]] || deny
[[ "$command" != *"$"* && "$command" != *"("* && "$command" != *")"* ]] || deny
[[ "$command" != *"$backtick"* ]] || deny

remaining="$command"
while [[ "$remaining" =~ ^cd[[:space:]]+[^[:space:]\;\&\|\<\>]+[[:space:]]+\&\&[[:space:]]+(.+)$ ]]; do
  remaining="${BASH_REMATCH[1]}"
done
[[ "$remaining" != *"&"* && "$remaining" != *"||"* ]] || deny

IFS='|' read -r -a segments <<<"$remaining"
[ "${#segments[@]}" -gt 0 ] || deny

for index in "${!segments[@]}"; do
  trim "${segments[$index]}"
  part="$REPLY"
  [ -n "$part" ] || deny

  if [ "$index" -gt 0 ]; then
    is_common_read "$part" || deny
  elif is_common_read "$part"; then
    :
  elif [ "$role" = "triager" ] && is_triage_read "$part"; then
    :
  elif { [ "$role" = "reviewer" ] || [ "$role" = "qa" ]; } && is_verification "$part"; then
    :
  else
    deny
  fi
done

allow
