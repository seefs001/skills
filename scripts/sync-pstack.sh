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
    s{In Claude Code, read \[the Claude Code adapter\]\(((?:\.\./)+)docs/harness/claude-code\.md\) once per session before you follow this skill\. It maps the Cursor names in pstack skills to Claude Code\.}{Read your harness adapter once per session before you follow this skill: [DeepSeek Harness]($1docs/harness/dsh.md) (always use `dsh.md` in DSH, including the `pi` preset) or standalone [Pi]($1docs/harness/pi.md). It maps the Cursor names in pstack skills to that harness.}g;
  '

# README's command table starts lines with "<skill>:". Only that file has it.
NAMES="$names_re" perl -pi -e 'BEGIN { $n = $ENV{NAMES} } s{^($n):(\s+)}{pstack-$1:$2}' "$STAGING/README.md"

# Fork overrides for poteto-mode: DSH/pi-preset clarity, lean principle loading,
# small-task exemption, 5-step read-only checkpoint, inline worker guardrails,
# todolist hygiene, and global confirmation gates.
perl -0777 -i - "$STAGING/skills/poteto-mode/SKILL.md" <<'PERL'
use strict;
use warnings;
while (<>) {
  s{\QRead your harness adapter once per session before you follow this skill: [DeepSeek Harness](../../docs/harness/dsh.md) (always use `dsh.md` in DSH, including the `pi` preset) or standalone [Pi](../../docs/harness/pi.md). It maps the Cursor names in pstack skills to that harness.\E}{Turn-1 gate before edits or delegation:\n1. Read your harness adapter once per session: [DeepSeek Harness](../../docs/harness/dsh.md) (always use `dsh.md` in DSH, including the `pi` preset) or standalone [Pi](../../docs/harness/pi.md). Batch this read in the same Step-1 read-only call or codemode script alongside initial read-only task reconnaissance so Turn 1 never burns a solo adapter-only round-trip; do not edit files or spawn subagents until it is read. Read `~/.dsh/pstack-models.md` only before your first subagent spawn (skip it on main-thread-only work).\n2. Classify the task before edits or delegation: a code playbook, focused read-only Q&A or external research, or the small-task exemption below.\n3. Before sending your final reply, check the output contract: goal restated at start, 1 to 3 genuine shaping principles named with the decision each changed (state none if no principle changed a choice; never pad), evidence or a label (`measured`, `inferred`, or `guess`) on claims, and the `Writing the reply` bans below.}
    or die "poteto-mode/SKILL.md: harness opener rewrite failed\n";
  s{\QCite only principles whose leaf SKILL.md you read this session.\E}{Apply relevant principles directly from the inline triggers below; only open a leaf `SKILL.md` when deep detail is needed. Name only principles that actually changed a decision (1 to 3 on short tasks, or state none); never pad.}
    or die "poteto-mode/SKILL.md: non-negotiables principle citation rewrite failed\n";
  s{\Q- First message → restate the user's goal and the smallest change that meets it, then proceed. Open each subagent brief, PR `## Why`, and final report with the goal.\E}{- First message → restate the user's goal and the smallest change that meets it, then proceed. Open each subagent brief, PR `## Why`, and final report with the goal.\n- Small-task exemption → single-file edits, local changes within <=15 steps, or focused read-only Q&A and fact-checks run directly on the main thread without mandatory subagents or heavy playbook scaffolding, while still keeping the Turn-1 gate and Non-negotiables (goal restatement, primary-source verification, genuine shaping principles, evidence labels, and `Writing the reply`).\n- External fact, docs, or CVE question → verify against primary sources directly and answer without forcing the codebase `Investigation` template; invoke `/research` only when the user wants a background report saved to the repo.\n- Read-only exploration checkpoint → after 5 consecutive read-only steps without an edit or answer, emit a 2-line status checkpoint with current hypothesis and next step.}
    or die "poteto-mode/SKILL.md: non-negotiables triggers rewrite failed\n";
  s{\Q- Starting any agent, whether a Task subagent or a Project worker → the first line of its kickoff is `Read <path>/worker.md before anything else.`, with `<path>` the absolute path of this skill's folder. The operator's rules live in skills that only load from a slash command, so they reach another agent no other way. Keep the rest of the kickoff to the goal and the task, plus this file's absolute path for a `poteto-agent`.\E}{- Starting any agent, whether a Task subagent or a Project worker → inline the 3 core operator guardrails directly into the kickoff instead of forcing a cold-start `Read worker.md` turn: (1) the kickoff bar is the whole bar (add no extra check/gate/sign-off), (2) obey user global confirmation gates (Git/external writes, browser auth, irreversible actions, unsolicited test edits), (3) block only on a failing run at HEAD or real user bug (report pre-existing issues in one line; emit a 2-line checkpoint after 5 read-only steps). Only point to `<path>/worker.md` when the worker needs PR formatting rules. Keep the rest of the kickoff to the goal and task, plus this file's absolute path for a `poteto-agent`.}
    or die "poteto-mode/SKILL.md: worker kickoff inline guardrails rewrite failed\n";
  s{\QRead the leaf skill in full for any principle you apply.\E}{Apply relevant principles directly from the inline triggers below; only open a leaf `SKILL.md` when deep detail is needed.}
    or die "poteto-mode/SKILL.md: principles leaf-reading rewrite failed\n";
  s{\Q**Just do it.** Use any MCP tool. Reversible work and external actions (team chat, ticket updates, kicking off evals) proceed without asking.\E}{**Global confirmation gates take precedence.** User global rules (Git writes, external writes, browser verification auth, irreversible deletions, and unsolicited unit tests or test-file edits) always override this section and every playbook.\n\n**Just do it (within global gates).** Use any read-only or reversible MCP tool within scope without asking; pause for every action gated by the user's global rules.}
    or die "poteto-mode/SKILL.md: autonomy precedence rewrite failed\n";
  s{\Q`/setup-pstack` writes `~/.cursor/rules/pstack-models.mdc`,\E}{`/setup-pstack` writes `~/.dsh/pstack-models.md` in DSH (`~/.cursor/rules/pstack-models.mdc` in Cursor),}
    or die "poteto-mode/SKILL.md: pstack-models path rewrite failed\n";
  s{\QWrite short declarative sentences with no long dash and no colon as a connector. Lead with what changes for the user. Give each claim its evidence or a label (measured, inferred, or guess). Never hand the human a check you could run.\E}{Write short declarative sentences. Hard bans from `unslop`: no em or en dashes, no colon as a mid-sentence connector (use a period or comma; a colon only introduces a list or example), no generic wrap-up line that restates the conclusion, and no agreement or chatbot opener. Lead with what changes for the user. Give each claim its evidence or a label (measured, inferred, or guess). Never hand the human a check you could run.}
    or die "poteto-mode/SKILL.md: writing-the-reply unslop bans rewrite failed\n";
  s{\QMatch the task to a playbook and open its steps at `playbooks/<title>.md`, with the title in kebab case. Copy its steps into the todolist tool first. Large, cross-cutting, or unattended work, or a task no playbook fits, routes to the **figure-it-out** skill.\E}{Match the task to a playbook and open its steps at `playbooks/<title>.md`, with the title in kebab case. Skip the todolist tool for short or routine tasks (<=10 steps); for long multi-phase runs, update it only in parallel with substantive tool calls and never spend a trailing turn just to mark items `done`. Large, cross-cutting, or unattended work, or a task no playbook fits, routes to the **figure-it-out** skill. Single-file edits, local changes within <=15 steps, and focused read-only Q&A or external fact-checks are exempt from mandatory subagents and heavy playbook scaffolding, while still keeping the Turn-1 gate and Non-negotiables.}
    or die "poteto-mode/SKILL.md: playbooks small-task rewrite failed\n";
  print;
}
PERL

perl -0777 -i - "$STAGING/skills/poteto-mode/worker.md" <<'PERL'
use strict;
use warnings;
while (<>) {
  s{\Q- If you start an agent, the first line of its kickoff is `Read <path>/worker.md before anything else.`, with `<path>` the absolute path of the folder that holds this file.\E}{- If you start an agent, inline the 3 core guardrails (kickoff bar is the whole bar, obey global confirmation gates, block only on HEAD failures or real user bugs) instead of forcing a cold-start `Read worker.md` turn; reference `<path>/worker.md` only if the child will open a PR.}
    or die "poteto-mode/worker.md: inline guardrails rewrite failed\n";
  s{\Q- Never call a tool that shows a person a question. Make any choice you can undo, then say what you chose and why. Stop only for a deploy, deleted data, a force-push to a shared branch, or a message to someone outside the run.\E}{- Follow the user's global confirmation gates (Git writes, external writes, browser auth, irreversible actions, and unsolicited test edits); never silently bypass them. Make any other reversible choice within scope, then say what you chose and why.\n- After 5 consecutive read-only steps without an edit or answer, emit a 2-line status checkpoint with current hypothesis and next step.}
    or die "poteto-mode/worker.md: confirmation gate rewrite failed\n";
  print;
}
PERL

perl -0777 -i - "$STAGING/skills/poteto-mode/playbooks/feature.md" <<'PERL'
use strict;
use warnings;
while (<>) {
  s{\Q**You own the design. Plan, review, verify.** Delegate implementation. Stay in the lead.\E}{**You own the design. Plan, review, verify.** Delegate implementation on multi-file or >15-step work; single-file or <=15-step local edits run directly on the main thread without mandatory subagents or heavy scaffolding. Stay in the lead.}
    or die "poteto-mode/playbooks/feature.md: lead small-task rewrite failed\n";
  s{\QMandatory: no skip-with-reason escape, and Laziness Protocol does not override it (the gain is review separation, not lines saved).\E}{Mandatory for multi-file or >15-step work (single-file or <=15-step local edits are exempt and run directly on the main thread); for larger work, Laziness Protocol does not override delegation (the gain is review separation, not lines saved).}
    or die "poteto-mode/playbooks/feature.md: delegation exemption rewrite failed\n";
  s{\QCommit liberally.\E}{Keep work in a clean local diff; only commit when the user requests it (respect the user's Git confirmation boundary).}
    or die "poteto-mode/playbooks/feature.md: commit boundary rewrite failed\n";
  s{\Q6. Rebase into small, ordered commits. Stack follow-ups.
   Use the **sequence-verifiable-units** principle skill, building, verifying, and committing each small unit before the next.\E}{6. When the user requests commits, organize changes into small, ordered commits (only rebase or rewrite history with explicit user confirmation). Stack follow-ups.
   Use the **sequence-verifiable-units** principle skill, building and verifying each small unit before the next (committing only when requested).}
    or die "poteto-mode/playbooks/feature.md: step 6 commit boundary rewrite failed\n";
  s{\Q8. Run **Opening a PR**.\E}{8. Only when the user asks to open a PR, run **Opening a PR**.}
    or die "poteto-mode/playbooks/feature.md: step 8 PR boundary rewrite failed\n";
  print;
}
PERL

perl -0777 -i - "$STAGING/skills/poteto-help/SKILL.md" <<'PERL'
use strict;
use warnings;
while (<>) {
  s{\Q- No `~/.cursor/rules/pstack-models.mdc` means `/setup-pstack` hasn't run for this user, so every role uses its default model.\E}{- No `~/.dsh/pstack-models.md` in DSH (`~/.cursor/rules/pstack-models.mdc` in Cursor) means `/setup-pstack` hasn't run for this user, so every role uses its default model.}
    or die "poteto-help/SKILL.md: pstack-models path rewrite failed\n";
  print;
}
PERL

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
