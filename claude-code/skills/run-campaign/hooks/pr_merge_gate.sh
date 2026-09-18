#!/usr/bin/env bash
# PreToolUse(Bash) hook — merge gate for campaign repos.
#
# Blocks `gh pr merge` unless the PR carries a fresh reviewer verdict for its CURRENT
# head commit: an issue comment or review whose body contains
#   Review verdict: APPROVE <sha>
# where <sha> (7–40 hex chars) is a prefix of the PR's head commit, and the PR body
# carries the "## Local validation" block the CI policy check expects.
#
# Active only when the session's project directory contains
# docs/working/*-operating-brief.md (a campaign is running there). While active it
# fails CLOSED: a merge the gate cannot verify is refused with a reason the model can
# act on. Inactive or on a non-merge command it exits 0 immediately.
#
# There is deliberately no in-session bypass. To merge without a verdict, run the merge
# in a plain terminal or remove this hook from ~/.claude/settings.json.
input="$(cat 2>/dev/null || true)"
command -v jq >/dev/null 2>&1 || exit 0
cmd="$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null || true)"
[ -z "$cmd" ] && exit 0
norm="$(printf '%s' "$cmd" | tr -s '[:space:]' ' ')"
printf '%s' "$norm" | grep -Eq '(^|[;&|(] ?)gh pr merge( |$)' || exit 0
merges="$(printf '%s' "$norm" | grep -Eo '(^|[;&|(] ?)gh pr merge( |$)' | wc -l)"

dir="${CLAUDE_PROJECT_DIR:-}"
[ -z "$dir" ] && dir="$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null || true)"
[ -z "$dir" ] && dir="$PWD"
# Only inside a worktree the root session marked as working the campaign
# (touch "$(git rev-parse --git-dir)/campaign-active"). Other sessions are not gated.
gitdir="$(git -C "$dir" rev-parse --git-dir 2>/dev/null || true)"
[ -n "$gitdir" ] || exit 0
case "$gitdir" in /*) ;; *) gitdir="$dir/$gitdir" ;; esac
[ -f "$gitdir/campaign-active" ] || exit 0
shopt -s nullglob
briefs=("$dir"/docs/working/*-operating-brief.md)
[ ${#briefs[@]} -eq 0 ] && exit 0
# Active only while at least one brief is unexpired ("<!-- inject:until YYYY-MM-DD -->").
active=0
for f in "${briefs[@]}"; do
  until="$(grep -Eo '<!-- inject:until [0-9]{4}-[0-9]{2}-[0-9]{2} -->' "$f" | grep -Eo '[0-9]{4}-[0-9]{2}-[0-9]{2}' | head -1)"
  if [ -z "$until" ] || [ ! "$(date -u +%F)" \> "$until" ]; then active=1; fi
done
[ $active -eq 1 ] || exit 0

deny() {
  echo "MERGE BLOCKED by pr_merge_gate: $1" >&2
  echo "Rule: a merge needs 'Review verdict: APPROVE <head-sha>' posted on the PR by a fresh reviewer for the CURRENT head commit, plus the '## Local validation' block in the PR body. Run the reviewer on this commit (operating brief, appendix B), let it post the verdict, then retry. Hook: ~/.claude/skills/run-campaign/hooks/pr_merge_gate.sh" >&2
  exit 2
}

[ "$merges" -le 1 ] || deny "the command contains $merges 'gh pr merge' calls; the gate verifies one PR per command. Run one merge per Bash call."

if [ -z "${GH_TOKEN:-}" ] && [ -r "$HOME/.config/gh/automation-token" ]; then
  GH_TOKEN="$(cat "$HOME/.config/gh/automation-token")"; export GH_TOKEN
fi

# Repo flag (-R/--repo) and PR selector: prefer a number or URL, else the first
# non-flag token after "gh pr merge"; empty means "current branch" (gh's default).
repo_args=()
repo="$(printf '%s' "$norm" | grep -Eo -- '(-R|--repo)[ =][^ ]+' | head -1 | sed -E 's/^(-R|--repo)[ =]//')"
[ -n "$repo" ] && repo_args=(-R "$repo")
tail="$(printf '%s' "$norm" | sed -E 's/.*gh pr merge//')"
sel="$(printf '%s' "$tail" | tr ' ' '\n' | grep -E '^([0-9]+|https?://)' | head -1)"
[ -z "$sel" ] && sel="$(printf '%s' "$tail" | tr ' ' '\n' | grep -v '^-' | grep -v '^$' | head -1)"

json="$(gh pr view $sel "${repo_args[@]}" --json number,headRefOid,body,comments,reviews 2>/dev/null)" \
  || deny "could not read PR '${sel:-<current branch>}' ${repo:+in $repo }via gh; the review cannot be verified."
[ -z "$json" ] && deny "gh returned no PR data for '${sel:-<current branch>}'."
head_sha="$(printf '%s' "$json" | jq -r '.headRefOid')"
num="$(printf '%s' "$json" | jq -r '.number')"
printf '%s' "$json" | jq -r '.body // ""' | grep -q '## Local validation' \
  || deny "PR #$num body lacks the '## Local validation' block."
# Verdicts are read from the FIRST line of each comment/review body only, in
# chronological order; the last verdict that names the current head commit wins.
# A REJECT quoted or discussed further down a comment therefore never counts, and an
# APPROVE quoted inside a later REJECT never counts either.
firsts="$(printf '%s' "$json" | jq -r '[(.comments // [])[].body, (.reviews // [])[].body] | .[] | split("\n")[0]')"
last=""; seen_any=0
while IFS= read -r line; do
  case "$line" in
    "Review verdict: APPROVE "*|"Review verdict: REJECT "*) ;;
    *) continue ;;
  esac
  seen_any=1
  sha="$(printf '%s' "$line" | grep -Eo '[0-9a-fA-F]{7,40}' | tail -1)"
  [ -n "$sha" ] || continue
  case "$head_sha" in "$sha"*) last="$line" ;; esac
done <<< "$firsts"
[ $seen_any -eq 1 ] || deny "PR #$num has no 'Review verdict: …' comment (head $head_sha)."
[ -n "$last" ] || deny "PR #$num has verdicts for other commits but none for the current head $head_sha. A new commit voids the review."
case "$last" in
  "Review verdict: APPROVE "*) exit 0 ;;
  *) deny "the latest verdict for head $head_sha on PR #$num is a REJECT." ;;
esac
