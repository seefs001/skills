#!/usr/bin/env bash
set -euo pipefail

# NOTE: This is a dev-only script, intended for use by maintainers of this repo.
# It is not a supported installer. Modifications to it, or requests for
# modifications, will not be approved.
#
# Links all skills in the repository into the local skill directories used by
# each agent harness:
#   - ~/.claude/skills: Claude Code
#   - ~/.agents/skills: Codex and other Agent Skills-compatible harnesses
# Also links vendored pstack harness adapters into ~/.{claude,agents}/docs/harness
# so relative links like ../../docs/harness/dsh.md resolve from symlinked skills.
# Each entry is a symlink into this repo. Use `git pull --recurse-submodules`
# to update installed skills, including initialized submodules.

REPO="$(cd -P "$(dirname "$0")/.." && pwd)"
DESTS=("$HOME/.claude/skills" "$HOME/.agents/skills")

canonical_existing_path() {
  local target="$1"
  local suffix=""
  while [ ! -e "$target" ] && [ "$target" != "/" ] && [ "$target" != "." ]; do
    suffix="/$(basename "$target")$suffix"
    target="$(dirname "$target")"
  done
  if [ -d "$target" ]; then
    printf '%s%s\n' "$(cd -P "$target" && pwd)" "$suffix"
  else
    local dir
    dir="$(cd -P "$(dirname "$target")" && pwd)"
    printf '%s/%s%s\n' "$dir" "$(basename "$target")" "$suffix"
  fi
}

# Collect the repo's skills once, link into every destination. `deprecated/`
# is retired, and `misc/` is kept around but rarely used and not promoted (see
# each bucket's own README): neither belongs in a daily-driver skill
# directory, so both are skipped here, same as everywhere else non-promoted
# skills are kept out. `in-progress/` IS still linked: it's public on purpose,
# feedback wanted, and this local install is exactly where that feedback loop
# runs.
names=()
srcs=()
while IFS= read -r -d '' skill_md; do
  src="$(dirname "$skill_md")"
  name="$(basename "$src")"
  if [ "${#names[@]}" -gt 0 ] && printf '%s\n' "${names[@]}" | grep -qxF "$name"; then
    echo "skip $src: duplicate repo skill name $name" >&2
    continue
  fi
  names+=("$name")
  srcs+=("$src")
done < <(find "$REPO/skills" -name SKILL.md -not -path '*/node_modules/*' -not -path '*/deprecated/*' -not -path '*/misc/*' -print0 | sort -z)

# Link vendored skills after repo-owned skills so local names win.
SUBMODULE_VENDORS=("vendor/ui-diff" "vendor/vtrivedy")
for sub in "${SUBMODULE_VENDORS[@]}"; do
  for skill_md in "$REPO/$sub/skills"/*/SKILL.md; do
    [ -f "$skill_md" ] && continue 2
  done
  echo "skip $sub: run git submodule update --init -- $sub and re-run this script" >&2
done

VENDOR_SKILL_ROOTS=(
  "$REPO/vendor/pstack/skills"
  "$REPO/vendor/cursor-team-kit/skills"
  "$REPO/vendor/mellamopablo/skills"
  "$REPO/vendor/ui-diff/skills"
  "$REPO/vendor/vtrivedy/skills"
)
for root in "${VENDOR_SKILL_ROOTS[@]}"; do
  for src in "$root"/*; do
    [ -f "$src/SKILL.md" ] || continue
    name="$(basename "$src")"
    if [ "${#names[@]}" -gt 0 ] && printf '%s\n' "${names[@]}" | grep -qxF "$name"; then
      echo "skip $src: name already linked"
      continue
    fi
    names+=("$name")
    srcs+=("$src")
  done
done

for DEST in "${DESTS[@]}"; do
  # If $DEST or an ancestor resolves into this repo, we'd end up writing the
  # per-skill symlinks back into the repo's own tree. Detect and bail out.
  resolved="$(canonical_existing_path "$DEST")"
  case "$resolved" in
    "$REPO"|"$REPO"/*)
      echo "error: $DEST resolves into this repo ($resolved)." >&2
      echo "Remove the symlink into this repo and re-run; the script will recreate it as a real dir." >&2
      exit 1
      ;;
  esac

  mkdir -p "$DEST"

  # Prune broken symlinks in $DEST that still point into this repo (e.g. removed or renamed skills).
  for entry in "$DEST"/*; do
    [ -L "$entry" ] || continue
    [ -e "$entry" ] && continue
    link_target="$(readlink "$entry")"
    case "$link_target" in
      "$REPO"/*)
        rm "$entry"
        echo "pruned stale link $(basename "$entry") -> $link_target ($DEST)"
        ;;
    esac
  done

  for i in "${!names[@]}"; do
    name="${names[$i]}"
    src="${srcs[$i]}"
    target="$DEST/$name"

    if [ -e "$target" ] && [ ! -L "$target" ]; then
      rm -rf "$target"
    fi

    ln -sfn "$src" "$target"
    echo "linked $name -> $src ($DEST)"
  done
done

# Expose vendored pstack harness adapters alongside symlinked skills so
# relative links such as ../../docs/harness/dsh.md resolve cleanly.
HARNESS_SRC="$REPO/vendor/pstack/docs/harness"
if [ -d "$HARNESS_SRC" ]; then
  for HARNESS_PARENT in "$HOME/.claude/docs" "$HOME/.agents/docs"; do
    resolved="$(canonical_existing_path "$HARNESS_PARENT")"
    case "$resolved" in
      "$REPO"|"$REPO"/*)
        echo "error: $HARNESS_PARENT resolves into this repo ($resolved)." >&2
        echo "Remove the symlink into this repo and re-run; the script will recreate it as a real dir." >&2
        exit 1
        ;;
    esac

    mkdir -p "$HARNESS_PARENT"
    target="$HARNESS_PARENT/harness"

    if [ -e "$target" ] && [ ! -L "$target" ]; then
      rm -rf "$target"
    fi

    ln -sfn "$HARNESS_SRC" "$target"
    echo "linked harness -> $HARNESS_SRC ($HARNESS_PARENT)"
  done
fi

# Expose vendored pstack agent prompts alongside symlinked skills so
# relative links such as ../../agents/comment-sicko.md resolve cleanly.
AGENTS_SRC="$REPO/vendor/pstack/agents"
if [ -d "$AGENTS_SRC" ]; then
  for AGENTS_PARENT in "$HOME/.claude" "$HOME/.agents"; do
    resolved="$(canonical_existing_path "$AGENTS_PARENT")"
    case "$resolved" in
      "$REPO"|"$REPO"/*)
        echo "error: $AGENTS_PARENT resolves into this repo ($resolved)." >&2
        echo "Remove the symlink into this repo and re-run; the script will recreate it as a real dir." >&2
        exit 1
        ;;
    esac

    mkdir -p "$AGENTS_PARENT"
    target="$AGENTS_PARENT/agents"

    if [ -e "$target" ] && [ ! -L "$target" ]; then
      rm -rf "$target"
    fi

    ln -sfn "$AGENTS_SRC" "$target"
    echo "linked agents -> $AGENTS_SRC ($AGENTS_PARENT)"
  done
fi
