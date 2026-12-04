#!/usr/bin/env bash
set -euo pipefail

# Manual sync of pstack (https://github.com/cursor/plugins/tree/main/pstack)
# into vendor/pstack/, adapted for DeepSeek Harness (DSH) and Pi. See
# "Vendored pstack" in AGENTS.md.
#
# 1. Copies upstream's generated Claude Code tree (harness/pstack/claude-code),
#    which already rewrites Cursor-only links.
# 2. Applies the mechanical adaptation below.
# 3. Keeps docs/harness/dsh.md and docs/harness/pi.md, the fork-owned adapters.
# 4. Copies every cursor-team-kit skill pstack names (such as `/deslop`) from
#    the same commit into vendor/cursor-team-kit/.
# 5. Prints what changed against the committed tree and what to do next.
# Nothing from the download is executed: the clone is only copied.
#
# Usage: scripts/sync-pstack.sh [ref]
#   No ref: re-sync the commit pinned in vendor/pstack/UPSTREAM (reproducible).
#   ref:    a branch, tag, or commit to upgrade to, e.g. `main`.

REPO="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$REPO/vendor/pstack"
TK_DEST="$REPO/vendor/cursor-team-kit"
PINNED="$(sed -n 's/^commit: *//p' "$DEST/UPSTREAM" 2>/dev/null || true)"
PINNED_VERSION="$(sed -n 's/^version: *//p' "$DEST/UPSTREAM" 2>/dev/null || true)"
REF="${1:-${PINNED:-main}}"
# Fork-owned adapters, one per local harness. Every skill opener links both.
ADAPTERS=(docs/harness/dsh.md docs/harness/pi.md)
# Upstream test corpora the local runtimes never load (about half the tree).
EXCLUDE=(skills/statechart/scripts/test)
TMP="$(mktemp -d)"
# Stage on the same filesystem so DEST is swapped only after every rewrite
# succeeds.
STAGING="$(dirname "$DEST")/.pstack.staging.$$"
TK_STAGING="$(dirname "$DEST")/.cursor-team-kit.staging.$$"
trap 'rm -rf "$TMP" "$STAGING" "$TK_STAGING"' EXIT

# Skill names this repo already owns. pstack's copies get a pstack- prefix.
RENAMES=(tdd teach)

# Fetch works for a branch, tag, or full commit SHA alike.
git init --quiet "$TMP/plugins"
git -C "$TMP/plugins" remote add origin https://github.com/cursor/plugins.git
git -C "$TMP/plugins" sparse-checkout set harness/pstack/claude-code cursor-team-kit
git -C "$TMP/plugins" fetch --quiet --depth 1 --filter=blob:none origin "$REF"
git -C "$TMP/plugins" checkout --quiet FETCH_HEAD
SRC="$TMP/plugins/harness/pstack/claude-code"
TK_SRC="$TMP/plugins/cursor-team-kit"
[ -f "$SRC/plugin.json" ] || { echo "error: upstream layout changed, $SRC/plugin.json missing" >&2; exit 1; }
[ -d "$TK_SRC/skills" ] || { echo "error: upstream layout changed, $TK_SRC/skills missing" >&2; exit 1; }

mkdir -p "$STAGING"
cp -R "$SRC/." "$STAGING/"
find "$STAGING" -name node_modules -prune -exec rm -rf {} +
for path in "${EXCLUDE[@]}"; do rm -rf "${STAGING:?}/$path"; done

for a in "${ADAPTERS[@]}"; do
  if [ -f "$DEST/$a" ]; then
    cp "$DEST/$a" "$STAGING/$a"
  else
    echo "error: required fork adapter $DEST/$a is missing" >&2
    exit 1
  fi
done

# Rename skills that collide with this repo.
for n in "${RENAMES[@]}"; do
  if [ -d "$STAGING/skills/$n" ]; then
    mv "$STAGING/skills/$n" "$STAGING/skills/pstack-$n"
    perl -pi -e "s/^name: $n\$/name: pstack-$n/" "$STAGING/skills/pstack-$n/SKILL.md"
  fi
done
names_re="$(IFS='|'; echo "${RENAMES[*]}")"

# Mechanical rewrites across every markdown file except the two adapters.
# Keep `/pstack:<name>` untouched where upstream explains Claude Code's plugin
# prefix; DSH and Pi command syntax is mapped by their harness adapters.
find "$STAGING" -name '*.md' -not -path "*/docs/harness/*" -print0 |
  NAMES="$names_re" xargs -0 perl -pi -e '
    BEGIN { $n = $ENV{NAMES} }
    s{(\.\./|skills/)($n)/}{$1pstack-$2/}g;
    s{(?<![\w/-])/($n)\b}{/pstack-$1}g;
    s{\*\*($n)\*\* skill}{**pstack-$1** skill}g;
    s{`($n)`, and the principles}{`pstack-$1`, and the principles}g;
    s{`pstack:(poteto-agent|comment-sicko)`}{`$1`}g;
    s{In Claude Code, read \[the Claude Code adapter\]\(((?:\.\./)+)docs/harness/claude-code\.md\) once per session before you follow this skill\. It maps the Cursor names in pstack skills to Claude Code\.}{Read your harness adapter once per session before you follow this skill: [DeepSeek Harness]($1docs/harness/dsh.md) or [Pi]($1docs/harness/pi.md). It maps the Cursor names in pstack skills to that harness.}g;
  '

# README's command table starts lines with "<skill>:". Only that file has it.
NAMES="$names_re" perl -pi -e 'BEGIN { $n = $ENV{NAMES} } s{^($n):(\s+)}{pstack-$1:$2}' "$STAGING/README.md"

# cursor-team-kit skills that pstack names in backticks (`deslop`, `/deslop`).
# Vendoring them lets those steps run in DSH and Pi instead of being skipped.
mkdir -p "$TK_STAGING/skills"
cp "$TK_SRC/LICENSE" "$TK_STAGING/LICENSE"
TK_NAMES=""
for d in "$TK_SRC"/skills/*/; do
  n="$(basename "$d")"
  grep -rqF --include='*.md' -e "\`$n\`" -e "\`/$n\`" "$STAGING" || continue
  cp -R "${d%/}" "$TK_STAGING/skills/"
  TK_NAMES="${TK_NAMES:+$TK_NAMES }$n"
done

COMMIT="$(git -C "$TMP/plugins" rev-parse HEAD)"
VERSION="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$STAGING/plugin.json" | head -1)"
cat > "$STAGING/UPSTREAM" <<EOF
source: https://github.com/cursor/plugins/tree/$COMMIT/harness/pstack/claude-code
commit: $COMMIT
version: $VERSION
EOF
cat > "$TK_STAGING/UPSTREAM" <<EOF
source: https://github.com/cursor/plugins/tree/$COMMIT/cursor-team-kit
commit: $COMMIT
skills: ${TK_NAMES:-none}
EOF

rm -rf "$DEST" "$TK_DEST"
mv "$STAGING" "$DEST"
mv "$TK_STAGING" "$TK_DEST"

echo "synced pstack $VERSION ($COMMIT) into vendor/pstack, was ${PINNED_VERSION:-none} (${PINNED:-none})"
echo "vendored cursor-team-kit skills: ${TK_NAMES:-none}"

# Report against the committed tree, so a re-run prints the same list.
changes="$(git -C "$REPO" status --porcelain --untracked-files=all -- vendor/pstack vendor/cursor-team-kit |
  grep -vE '^.. vendor/(pstack|cursor-team-kit)/UPSTREAM$' || true)"
# $1 is a status-code group, so the skill name is the second group.
skills_with() { sed -nE "s#^$1 vendor/[^/]+/skills/([^/]+)/SKILL\.md\$#\2#p" <<< "$changes" | paste -sd ' ' -; }
added="$(skills_with '(\?\?|A.)')"
removed="$(skills_with '(D.|.D)')"

if [ -z "$changes" ]; then
  cat <<'EOF'
content: unchanged against the committed tree (metadata-only sync)
next:
  - scripts/check-fork.sh
  - FORK-CHANGELOG.md: one line with the pin and "content unchanged, so routing, docs, and adapters still apply". Edit nothing else.
EOF
  exit 0
fi

count="$(wc -l <<< "$changes" | tr -d ' ')"
echo "content: $count changed paths against the committed tree"
sed -n '1,40s/^/  /p' <<< "$changes"
if [ "$count" -gt 40 ]; then echo "  ... $((count - 40)) more: git status -- vendor/pstack vendor/cursor-team-kit"; fi
echo "next:"
echo "  - Read every changed SKILL.md, playbook, and guide page listed above."
if [ -n "$added" ]; then
  echo "  - New skills: $added. For each one that does the same job as a skill under skills/, add a row to \"Overlap boundaries\" in skills/engineering/ask-matt/PSTACK.md and to the route table in docs/engineering/ask-matt.md. Otherwise edit nothing: poteto-help maps pstack skills."
fi
if [ -n "$removed" ]; then
  echo "  - Removed skills: $removed. Delete their routes from skills/engineering/ask-matt/PSTACK.md and docs/engineering/ask-matt.md."
fi
echo "  - Changed skills: if PSTACK.md or docs/engineering/ask-matt.md describes the entry point, name, behaviour, or runtime limit that changed, update that sentence. Otherwise edit nothing."
if grep -q 'docs/harness/claude-code\.md$' <<< "$changes"; then
  echo "  - claude-code.md changed: scripts/check-fork.sh prints the diff to port into dsh.md and pi.md."
fi
if [ -n "$added$removed" ]; then echo "  - scripts/link-skills.sh"; fi
echo "  - scripts/check-fork.sh until it prints \"fork invariants ok\". Each FAIL line names the file and the fix."
echo "  - FORK-CHANGELOG.md: what changed upstream, and which files you edited for it, or why none needed an edit."
