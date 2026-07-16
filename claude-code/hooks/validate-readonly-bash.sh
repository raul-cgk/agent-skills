#!/usr/bin/env bash
set -euo pipefail

role="${1:-}"
input="$(cat)"
command="$(jq -r '.tool_input.command // empty' <<<"$input")"

deny() {
  printf 'Blocked for %s: only approved read-only Git and GitHub commands are allowed.\n' "$role" >&2
  exit 2
}

case "$role" in
  reviewer|triager) ;;
  *) deny ;;
esac

[ -n "$command" ] || deny

# Reject shell composition and options that can write files or launch a browser.
[[ "$command" != *$'\n'* ]] || deny
[[ ! "$command" =~ [\;\&\|\<\>\`\$\(\)] ]] || deny
[[ ! "$command" =~ (^|[[:space:]])--(output|web)(=|[[:space:]]|$) ]] || deny


case "$command" in
  "git status"|"git status "*|\
  "git diff"|"git diff "*|\
  "git log"|"git log "*|\
  "git show"|"git show "*|\
  "git blame "*)
    exit 0
    ;;
  "gh issue view "*|\
  "gh pr view "*|\
  "gh pr diff "*|\
  "gh pr checks "*)
    exit 0
    ;;
esac

if [ "$role" = "triager" ]; then
  case "$command" in
    "gh issue list"|"gh issue list "*|\
    "gh pr list"|"gh pr list "*|\
    "gh repo list"|"gh repo list "*|\
    "gh repo view"|"gh repo view "*)
      exit 0
      ;;
  esac
fi

deny
