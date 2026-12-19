#!/usr/bin/env bash
# It's a Lifestyle: the checks GitHub Actions used to run, run locally before every push.
# Fast checks by default; --full also runs nothing (all checks are fast). Stops at the first failure.
# © 2026 Cyber Affinity LLC. All rights reserved.
set -euo pipefail
cd "$(dirname "$0")/.."

run_full_checks=false
case "${1:-}" in
  --full) run_full_checks=true ;;
  "") ;;
  *) echo "Usage: scripts/check.sh [--full]" >&2; exit 2 ;;
esac

skipped_checks=()
step() { printf '\n==> %s\n' "$1"; }
skip() { printf '\n--> SKIPPED: %s\n' "$1"; skipped_checks+=("$1"); }
is_macos() { [[ "$(uname)" == "Darwin" ]]; }
has_tool() { command -v "$1" >/dev/null 2>&1; }

# Installs exact dependencies, but only when the lockfile changed since the last install.
install_dependencies() {
  local folder="$1" lock_hash stamp="$1/node_modules/.check-lock-hash"
  lock_hash=$( (shasum -a 256 "$folder/package-lock.json" 2>/dev/null || sha256sum "$folder/package-lock.json") | cut -d' ' -f1)
  if [[ ! -f "$stamp" || "$(cat "$stamp")" != "$lock_hash" ]]; then
    step "Install exact dependencies ($folder)"
    (cd "$folder" && npm ci --no-audit --no-fund ${NPM_CI_FLAGS:-})
    echo "$lock_hash" > "$stamp"
  fi
}

install_dependencies .
step "Type check"; npm run typecheck
step "Lint"; npm run lint
step "Dependency audit (high and critical fail)"; npm audit --audit-level=high
if $run_full_checks; then echo "No extra full checks for this repo."; fi

if (( ${#skipped_checks[@]} > 0 )); then
  printf '\nPassed, with %d check(s) skipped:\n' "${#skipped_checks[@]}"
  printf '  - %s\n' "${skipped_checks[@]}"
  echo "Run the skipped checks on a machine that has them before merging to main."
else
  printf '\nAll checks passed.\n'
fi
