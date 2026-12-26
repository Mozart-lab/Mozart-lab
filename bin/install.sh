#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")/.."
cd "$(pwd -P)"
name=$(basename "$PWD")
case "${1:-}" in
  --dry-run) preview=yes ;;
  '') preview=no ;;
  *) echo 'Usage: ./bin/install.sh [--dry-run]' >&2; exit 2 ;;
esac
[ "$(git branch --show-current)" = next ] || { echo "Switch $name to next first" >&2; exit 1; }
[ -f README.md ] || exit 1
if [ "$preview" = no ]; then
  status=$(git status --porcelain)
  [ -z "$status" ] || { echo "Skipping dirty checkout: $name" >&2; exit 1; }
  lock=$(git rev-parse --git-path mozart-run.lock)
  mkdir "$lock" || exit 1
  trap 'rmdir "$lock"' EXIT
  trap 'exit 130' INT TERM HUP
fi
scope="Work only in this Mozart-lab repository ($name). Read README.md. Preserve existing work and bin scripts. No secrets, external services, publishing, commits, pushes or branch changes. Use local tests. Report changes and limitations."
ran=0
stage() {
  tool=$1
  shift
  if ! command -v "$tool" >/dev/null 2>&1; then echo "Unavailable: $tool" >&2; return 0; fi
  echo "$name / $tool"
  if [ "$preview" = yes ]; then printf '%s\n' "$*"; else "$tool" "$@" </dev/null; fi
  ran=1
}
stage agy --dangerously-skip-permissions -p "$scope Implement the README suggested next step as a small usable first version. For a lesson or planning project, write the actual content. For code, include a runnable example and a test. Document usage."
stage gemini --yolo -p "$scope Check the implementation against the suggested step. Fix factual errors and missing examples."
stage codex exec --sandbox workspace-write "$scope Test the result, fix concrete defects and document how to verify it."
cursor=cursor-agent
if ! command -v cursor-agent >/dev/null 2>&1 && command -v agent >/dev/null 2>&1; then cursor=agent; fi
stage "$cursor" -p --force "$scope Improve usability and accessibility where relevant. Keep changes minimal and rerun affected tests."
stage claude --dangerously-skip-permissions -p "$scope Brief final review only. No edits. List blockers in under 100 words."
[ "$ran" = 1 ]
