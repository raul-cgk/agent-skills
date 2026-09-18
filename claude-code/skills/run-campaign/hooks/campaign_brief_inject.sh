#!/usr/bin/env bash
# SessionStart hook — re-inject a campaign operating brief so the working agreement
# survives session start, resume and compaction.
#
# Looks for docs/working/*-operating-brief.md in the session's project directory and
# prints the block between "<!-- inject:start -->" and "<!-- inject:end -->" of each.
# Prints nothing when no brief exists. Fails OPEN (exit 0) on any internal error.
input="$(cat 2>/dev/null || true)"
dir="${CLAUDE_PROJECT_DIR:-}"
if [ -z "$dir" ] && command -v jq >/dev/null 2>&1; then
  dir="$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null || true)"
fi
[ -z "$dir" ] && dir="$PWD"
# Only inside a worktree the root session marked as working the campaign
# (touch "$(git rev-parse --git-dir)/campaign-active"). Other sessions see nothing.
gitdir="$(git -C "$dir" rev-parse --git-dir 2>/dev/null || true)"
[ -n "$gitdir" ] || exit 0
case "$gitdir" in /*) ;; *) gitdir="$dir/$gitdir" ;; esac
[ -f "$gitdir/campaign-active" ] || exit 0
shopt -s nullglob
for f in "$dir"/docs/working/*-operating-brief.md; do
  rel="${f#"$dir"/}"
  # Expiry: a line "<!-- inject:until YYYY-MM-DD -->" switches the brief off after that date.
  until="$(grep -Eo '<!-- inject:until [0-9]{4}-[0-9]{2}-[0-9]{2} -->' "$f" | grep -Eo '[0-9]{4}-[0-9]{2}-[0-9]{2}' | head -1)"
  if [ -n "$until" ] && [ "$(date -u +%F)" \> "$until" ]; then
    echo "Campaign operating brief $rel expired on $until and is no longer injected; retire it (move to docs/working/archive/) or extend the inject:until date."
    continue
  fi
  echo "=== Campaign operating brief, auto-injected by the SessionStart hook from $rel ==="
  awk '/<!-- inject:start -->/{p=1;next} /<!-- inject:end -->/{p=0} p' "$f"
  echo "=== End of brief. Worker and reviewer templates: $rel, appendices A and B. Process skill: run-campaign ==="
done
exit 0
