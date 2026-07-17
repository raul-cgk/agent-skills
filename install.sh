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

Selecting maintainer-orchestrator also installs github-triage,
github-autoreview, implementation/review/QA profiles, and required hook/config files.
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
  github-autoreview
  github-issues
  github-triage
  maintainer-orchestrator
  skill-authoring
  skill-evaluator
  work-planning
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

if contains maintainer-orchestrator "${requested[@]}"; then
  for dependency in github-triage github-autoreview; do
    contains "$dependency" "${requested[@]}" || requested+=("$dependency")
  done
fi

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

install_agents() {
  local source="$1" destination="$2" file
  for file in "$source"/*; do
    [ -f "$file" ] || continue
    install_path "$file" "$destination/$(basename "$file")"
  done
}

install_claude() {
  echo "Claude Code skills:"
  install_skills claude-code "$HOME/.claude/skills"

  if contains maintainer-orchestrator "${requested[@]}"; then
    echo "Claude Code maintainer workflow assets:"
    install_agents "$repo/claude-code/agents" "$HOME/.claude/agents"
    install_path "$repo/claude-code/hooks/validate-readonly-bash.sh" \
      "$HOME/.claude/hooks/agent-skills/validate-readonly-bash.sh"
  fi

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

  if contains maintainer-orchestrator "${requested[@]}"; then
    echo "Codex maintainer workflow assets:"
    install_agents "$repo/codex/agents" "$HOME/.codex/agents"
    install_path "$repo/codex/config-snippets/orchestrator-agents.toml" \
      "$HOME/.codex/agent-skills/orchestrator-agents.toml"
    echo "  config not merged: review ~/.codex/agent-skills/orchestrator-agents.toml"
  fi

}

echo "Installing from $repo (harness: $mode, method: $method)"
case "$mode" in
  all) install_claude; install_codex ;;
  claude) install_claude ;;
  codex) install_codex ;;
esac

echo "Done. Copied skills are standalone; development links require this repository."
