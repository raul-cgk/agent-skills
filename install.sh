#!/usr/bin/env bash
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mode=all
method=copy
replace=0
declare -a requested=()

usage() {
  cat <<'EOF'
Usage: ./install.sh [all|claude|codex] [skill ...] [options]

Options:
  --copy          Copy self-contained skill folders (default).
  --dev-link      Link folders into this clone for local development.
  --replace       Replace differing existing targets without a backup.
  -h, --help      Show this help.

run-campaign's hooks and worktree script are not installed automatically; see its SKILL.md.
EOF
}

for arg in "$@"; do
  case "$arg" in
    all) mode=all ;;
    claude|claude-code) mode=claude ;;
    codex) mode=codex ;;
    --copy) method=copy ;;
    --dev-link) method=link ;;
    --replace) replace=1 ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "unknown option: $arg" >&2; usage >&2; exit 2 ;;
    *) requested+=("$arg") ;;
  esac
done

all_skills=(
  chart-campaign
  code-change-review
  github-triage
  run-campaign
  skill-authoring
  skill-evaluator
  to-issues
)

contains() {
  local candidate="$1" item
  shift
  for item in "$@"; do
    [ "$candidate" = "$item" ] && return 0
  done
  return 1
}

if [ "${#requested[@]}" -eq 0 ]; then
  requested=("${all_skills[@]}")
fi

for skill in "${requested[@]}"; do
  contains "$skill" "${all_skills[@]}" || {
    echo "unknown skill: $skill" >&2
    exit 2
  }
done

same_content() {
  local src="$1" dst="$2"
  if [ -d "$src" ] && [ -d "$dst" ]; then
    diff -qr "$src" "$dst" >/dev/null
  elif [ -f "$src" ] && [ -f "$dst" ]; then
    cmp -s "$src" "$dst"
  else
    return 1
  fi
}

prepare_target() {
  local src="$1" dst="$2"
  if [ -L "$dst" ]; then
    if [ "$method" = link ] && [ "$(readlink "$dst")" = "$src" ]; then
      return 2
    fi
  elif [ -e "$dst" ]; then
    if [ "$method" = copy ] && same_content "$src" "$dst"; then
      return 2
    fi
  else
    return 0
  fi

  [ "$replace" -eq 1 ] || {
    echo "target differs: $dst (rerun with --replace)" >&2
    return 1
  }
  rm -rf "$dst"
}

install_path() {
  local src="${1%/}" dst="$2" tmp="$2.tmp.$$" status
  [ -e "$src" ] || { echo "missing source: $src" >&2; return 1; }
  mkdir -p "$(dirname "$dst")"

  if prepare_target "$src" "$dst"; then
    status=0
  else
    status=$?
    [ "$status" -eq 2 ] || return "$status"
    echo "  $(basename "$dst") [unchanged]"
    return 0
  fi

  if [ "$method" = link ]; then
    ln -s "$src" "$dst"
  else
    rm -rf "$tmp"
    if [ -d "$src" ]; then
      cp -R "$src" "$tmp"
    else
      cp "$src" "$tmp"
    fi
    mv "$tmp" "$dst"
  fi
  echo "  $(basename "$dst") [$method]"
}

install_skills() {
  local harness="$1" destination="$2" skill
  for skill in "${requested[@]}"; do
    install_path "$repo/$harness/skills/$skill" "$destination/$skill"
  done
}

install_claude() {
  echo "Claude Code skills:"
  install_skills claude-code "$HOME/.claude/skills"
}

install_codex() {
  echo "Codex skills:"
  install_skills codex "$HOME/.agents/skills"

  local skill legacy
  for skill in "${requested[@]}"; do
    legacy="$HOME/.codex/skills/$skill"
    if [ -L "$legacy" ] || [ "${CODEX_LEGACY_SKILLS:-0}" = 1 ]; then
      install_path "$repo/codex/skills/$skill" "$legacy"
    fi
  done
}

echo "Installing from $repo (harness: $mode, method: $method)"
case "$mode" in
  all) install_claude; install_codex ;;
  claude) install_claude ;;
  codex) install_codex ;;
esac

echo "Done. Copied skills are standalone; development links require this repository."
