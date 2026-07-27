#!/usr/bin/env bash
# Require every substantive change on this branch to declare, in a commit message,
# what it compounded — a record that ships in this diff, or an explicit
# "nothing, because…".
#
# A commit message is the carrier because it needs no API call, survives
# squash-merge, and stays visible in review.
#
# Usage:
#   BASE_REF=origin/main scripts/ci/lint-compound.sh
#
# Configuration, both optional and space-separated:
#   COMPOUND_PATHS   prefixes/globs that count as substantive. When set, ONLY
#                    these count (include-list mode) — e.g. "src/ prisma/".
#   COMPOUND_EXEMPT  prefixes/globs that never count. Used when COMPOUND_PATHS is
#                    unset (exempt-list mode); defaults below.
#
# Prefer the include-list once you know your repo: an exempt list quietly widens
# every time someone adds a top-level directory.
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
cd "$repo_root"

: "${COMPOUND_EXEMPT:=docs/ doc/ .github/ .claude/ .agents/ test/ tests/ spec/ *.md LICENSE}"

base="${BASE_REF:-}"
if [ -z "$base" ]; then
  for candidate in origin/main origin/master main master; do
    if git rev-parse --verify -q "$candidate" >/dev/null 2>&1; then
      base="$candidate"
      break
    fi
  done
fi
if [ -z "$base" ] || ! git rev-parse --verify -q "$base" >/dev/null 2>&1; then
  echo "::error::BASE_REF '${base:-<none found>}' does not resolve — refusing to pass on an empty diff." >&2
  exit 1
fi

# Three dots: changes since the merge base, i.e. this branch's own work. (For
# `git log` below, three dots would mean the symmetric difference instead — see
# the comment there.)
mapfile -t changed < <(git diff --name-only "$base"...HEAD)

matches_any() {
  local path="$1" pattern
  shift
  for pattern in "$@"; do
    case "$pattern" in
      */) [ "${path#"$pattern"}" != "$path" ] && return 0 ;;
      *)  # shellcheck disable=SC2254  # $pattern is a glob on purpose
          case "$path" in $pattern) return 0 ;; esac ;;
    esac
  done
  return 1
}

read -ra include_patterns <<<"${COMPOUND_PATHS:-}"
read -ra exempt_patterns <<<"$COMPOUND_EXEMPT"

substantive=()
for f in "${changed[@]}"; do
  [ -n "$f" ] || continue
  if [ "${#include_patterns[@]}" -gt 0 ]; then
    matches_any "$f" "${include_patterns[@]}" && substantive+=("$f")
  else
    matches_any "$f" "${exempt_patterns[@]}" || substantive+=("$f")
  fi
done

if [ "${#substantive[@]}" -eq 0 ]; then
  echo "compound: no substantive change in this diff. OK."
  exit 0
fi

print_accepted_forms() {
  cat >&2 <<'EOF'
Put ONE of these lines in any commit message on this branch:

  compound: docs/adr/YYYY-MM-DD-slug.md     a record that SHIPS IN THIS DIFF —
                                            an ADR, a knowledge note, or the
                                            agent instructions file
  compound: docs/knowledge/a.md, AGENTS.md  several, comma- or space-separated
  compound: none — <why there is nothing worth recording>

The path form carries paths and nothing else: no trailing prose, no backticks,
no parentheses. Run the `compound` skill to make the call, then amend or add a
commit; do not merge around it.
EOF
}

# Two dots, deliberately. THREE would be the symmetric difference, which also
# scans everything merged into the base since this branch forked — so another
# branch's declaration would answer for this one. The mistake is easy precisely
# because `git diff <base>...HEAD` above IS correct: the two forms do not mean
# the same thing for `log` as they do for `diff`.
mapfile -t lines < <(git log --format=%B "$base..HEAD" | grep -iE '^[[:space:]]*compound:' || true)

if [ "${#lines[@]}" -eq 0 ]; then
  echo "::error::This branch changes substantive files but no commit message carries a 'compound:' line. Records ride the change that motivated them."
  printf '  substantive: %s\n' "${substantive[@]}"
  print_accepted_forms
  echo "compound: FAILED — no declaration." >&2
  exit 1
fi

failed=0
for line in "${lines[@]}"; do
  value="${line#*:}"
  value="$(printf '%s' "$value" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"

  if [ -z "$value" ]; then
    echo "::error::A 'compound:' line has no value."
    failed=1
    continue
  fi

  if printf '%s' "$value" | grep -qiE '^none([^[:alnum:]]|$)'; then
    # Strip `none` and a separator — em dash, en dash, hyphen, colon, or just
    # space. sed matches bytewise, so the multi-byte dashes are covered byte by
    # byte rather than as characters.
    reason="$(printf '%s' "$value" | sed -E 's/^[Nn][Oo][Nn][Ee]//; s/^[[:space:]]*[—–:-]*[[:space:]]*//')"
    # At least one alphanumeric: `none.` and `none —` are keystrokes, not reasons.
    if printf '%s' "$reason" | grep -q '[[:alnum:]]'; then
      echo "compound: declared none — ${reason}"
    else
      echo "::error::'compound: none' must say WHY there is nothing to record — a bare 'none' is a keystroke, not a judgement."
      failed=1
    fi
    continue
  fi

  # Otherwise every token is a path, and every path must be in the diff.
  # `read -ra` rather than an unquoted expansion: word-splitting alone would also
  # GLOB, so `compound: src/*` would expand against the worktree into paths that
  # are in the diff by construction — the exact rubber stamp this check prevents.
  IFS=', ' read -ra paths <<<"$value"
  for path in "${paths[@]}"; do
    [ -n "$path" ] || continue
    if printf '%s\n' "${changed[@]}" | grep -qxF -- "$path"; then
      echo "compound: ${path} — present in this diff."
    else
      echo "::error::'compound: ${path}' names a file that is NOT in this diff. Ship the record with the change, or declare 'none — <reason>'."
      failed=1
    fi
  done
done

if [ "$failed" -ne 0 ]; then
  print_accepted_forms
  echo "compound: FAILED — declaration present but invalid." >&2
  exit 1
fi

echo "compound: OK."
