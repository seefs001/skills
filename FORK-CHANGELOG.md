# Fork Changelog

This fork tracks [mattpocock/skills](https://github.com/mattpocock/skills) while
keeping Seefs-specific changes separate from the upstream release history.

Use this file for fork-only notes. The upstream package changelog remains in
[CHANGELOG.md](./CHANGELOG.md).

## 2027-01-02

### Vendored tisonkun/skills

- Pinned `vendor/tisonkun` submodule of [`tisonkun/skills`](https://github.com/tisonkun/skills) at `e6a0890278835678f44db55374c824fe37257759`, linking `intention-group` locally via `scripts/link-skills.sh` and mapping it in `AGENTS.md`, `skills/engineering/ask-matt/SKILL.md`, and `docs/engineering/ask-matt.md`.

## 2027-01-01

### Upstream and vendored sync

- Checked `upstream/main` (`558baad`), unchanged since the last sync.
- Synced pstack and cursor-team-kit to `6806285` (pstack `0.15.51`), content unchanged, so routing, docs, and adapters still apply.
- Re-checked MeLlamoPablo/skills (`13ddc1a`), `vendor/vtrivedy` (`0bfbf8c`), and `vendor/ui-diff` (`66454fb`, remote still unreachable), all unchanged.

## 2026-12-29

### Upstream and vendored sync

- Merged `upstream/main` at `558baad` (6 commits since `688f28b`).
  - Resolved 3 conflicts from #1654 (`implement` calling `/tdd` before changing behaviour) across `skills/engineering/implement/SKILL.md`, `docs/engineering/implement.md`, and `skills/engineering/README.md`, adopting the new `/tdd` trigger wording while keeping this fork's `state-modeling` step and decoupled `code-review` phase.
  - Dropped Mermaid's `securityLevel: "loose"` from `improve-codebase-architecture/HTML-REPORT.md` (#1652), added `.out-of-scope/grilling-pre-round-steps.md` (#1650), and added internal `aihero.dev` links to 4 skill docs (`codebase-design`, `domain-modeling`, `grill-with-docs`, `research`) (#1657). (#1651 was reverted in #1653.)
- Synced pstack and cursor-team-kit to `21a2ea8` (pstack `0.15.51`), content unchanged, so routing, docs, and adapters still apply.
- Re-checked MeLlamoPablo/skills (`13ddc1a`), `vendor/vtrivedy` (`0bfbf8c`), and `vendor/ui-diff` (`66454fb`, remote still unreachable), all unchanged.

## 2026-12-26

### Upstream and vendored sync

- Merged `upstream/main` at `688f28b` (1 commit since `9ea1c1c`). Added internal `aihero.dev` links across 6 skill docs (`retro`, `tdd`, `to-spec`, `to-tickets`, `grill-me`, `writing-for-agents`) (#1643).
- Synced pstack and cursor-team-kit to `3f7f415` (pstack `0.15.51`), content unchanged, so routing, docs, and adapters still apply.
- Re-checked MeLlamoPablo/skills (`13ddc1a`), unchanged.

## 2026-12-23

### Upstream and vendored sync

- Merged `upstream/main` at `9ea1c1c` (1 commit since `6634aff`). Updated the domain-modeling docs to show when to qualify a generic noun within one context and when separate contexts already disambiguate it (#1642).
- Synced pstack and cursor-team-kit to `48669ee` (pstack `0.15.51`), content unchanged, so routing, docs, and adapters still apply.
- Synced MeLlamoPablo/skills to `13ddc1a`. `summarize-pr` skips mechanical extractions, collapses sections and diffs marked as read, and flags later changes. Updated the ask-matt route and docs for repeat reviews.

## 2026-12-20

### Upstream and vendored sync

- Merged `upstream/main` at `6634aff` (2 commits since `61703f8`). The GitLab template uses `glab mr note create` (#1629). Wizard asks again instead of clearing an unreadable saved value on Enter (#1504). Updated the rerun advice in `docs/engineering/wizard.md`.
- Synced pstack and cursor-team-kit to `cd723e5` (pstack `0.15.51`), content unchanged, so routing, docs, and adapters still apply.
- Synced MeLlamoPablo/skills to `e55b2ec`. `summarize-pr` renders charts in Claude Code on the web and switches to unified diffs at 1000px or narrower. Updated the ask-matt route and docs for cloud chart rendering.

## 2026-12-18

### Poteto mode and global rule overrides

- Clarified in all five `global-agents/*.md` files that an explicitly user-invoked `/skill` (such as `/poteto-mode`) carries Priority 1 ("user's explicit request") within confirmation gates rather than being downgraded by "simple Q&A" shortcuts.
- Hardened the `poteto-mode/SKILL.md` fork rewrites in `scripts/sync-pstack.sh` and aligned `vendor/pstack/docs/harness/dsh.md`: turned the opener into an explicit Turn-1 gate (read `dsh.md` once per session; lazy-read `~/.dsh/pstack-models.md` only before the first subagent spawn), extended `Small-task exemption` to focused read-only Q&A and external fact-checks while keeping Non-negotiables, added a 1-line external fact/CVE/docs routing rule, discouraged performative principle padding, and inlined the high-miss `unslop` bans into `Writing the reply`.

### Upstream and vendored sync

- Merged `upstream/main` at `61703f8` (3 commits since `4cf254e`). Updated `docs/engineering/wayfinder.md` to explain why research blocks a grilling ticket and why an empty frontier does not finish a map with unspecified decisions (#1620, #1621). Setup dropped its instruction to edit symlink targets (#1616).
- Synced pstack and cursor-team-kit to `8519d08` (pstack `0.15.51`), content unchanged, so routing, docs, and adapters still apply.
- Synced MeLlamoPablo/skills to `21d93ef`. `summarize-pr` now uses GitHub REST for PR data and description edits. Updated the ask-matt route and docs to note the review thread fallback in Claude Code on the web.

## 2026-12-15

### Upstream and vendored sync

- Merged `upstream/main` at `4cf254e` (8 commits from `dc4eb4d`).
  - Renamed `skills/in-progress/chief-of-staff` to `skills/in-progress/ea` (#1612). Auto-merge kept this fork's bucket-relative `../../engineering/*/SKILL.md` procedure paths; updated `skills/engineering/ask-matt/SKILL.md` and `docs/engineering/ask-matt.md` to route to `/ea`, and re-ran `scripts/link-skills.sh` to replace the local `chief-of-staff` symlink with `ea`.
  - Resolved the single conflict in `skills/engineering/implement/SKILL.md` (#1608, which changed upstream's post-commit `code-review` line to review all commits made in the session) by keeping this fork's decoupled `code-review` phase (`implement` ends at committing to the current branch, matching `docs/engineering/implement.md`).
  - `code-review` dropped the 400-word cap on sub-agent reports (#1605). Auto-merge kept the fork's background execution and no-recursion instructions in step 4.
  - Removed `skills/misc/setup-pre-commit` (#1602), updated `improve-codebase-architecture` to name `codebase-design` as a skill rather than a slash command (#1604), limited `teach` citations to URLs opened in the current session (#1603), and added `.out-of-scope/grilling-question-metadata.md` (#1607, #1609).
- Synced `vendor/pstack/` and `vendor/cursor-team-kit/` (`scripts/sync-pstack.sh main`) from `0a7e681` (`0.15.51`) to `f99500f` (`0.15.51`). Content unchanged, so routing, docs, and adapters still apply.
- Checked `vendor/mellamopablo` (`ea5176c`, already current), `vendor/vtrivedy` (`0bfbf8c`, already current), and `vendor/ui-diff` (`66454fb`, remote still unreachable, unchanged).

## 2026-12-14

### Upstream and vendored sync

- Merged `upstream/main` at `dc4eb4d` (2 commits from `8497ce4`), cleanly with no conflicts.
  - `README.md` documents how to install one skill at a pinned commit SHA (#1589).
  - `setup-matt-pocock-skills` only offers to rename a `CONTEXT.md` that is a glossary (not an agent-context file) and edits symlinked `AGENTS.md`/`CLAUDE.md` through their targets (#1598).
  - No fork edits conflicted with or needed changes for these commits.
- Synced `vendor/pstack/` and `vendor/cursor-team-kit/` (`scripts/sync-pstack.sh main`) from `67f6abc` (`0.15.51`) to `0a7e681` (`0.15.51`). Content unchanged, so routing, docs, and adapters still apply.
- Synced `vendor/mellamopablo/` (`scripts/sync-mellamopablo.sh main`) from `f96531f` to `ea5176c`, adding `video-from-e2e` (`video-from-e2e-tree: 810d282`). Generalized `scripts/sync-mellamopablo.sh` to patch every vendored skill's `scripts/check-update.sh` and record per-skill tree SHAs in `vendor/mellamopablo/UPSTREAM`, updated `AGENTS.md`, `skills/engineering/ask-matt/SKILL.md`, and `docs/engineering/ask-matt.md`, and re-ran `scripts/link-skills.sh`.
- Checked `vendor/vtrivedy` (`0bfbf8c`, already current) and `vendor/ui-diff` (`66454fb`, remote still unreachable, unchanged).

## 2026-12-13

### Upstream and vendored sync

- Merged `upstream/main` at `8497ce4` (1 commit from `26fa27a`), cleanly with no conflicts.
  - `wayfinder` and the `setup-matt-pocock-skills` issue-tracker docs now place each resolved decision context pointer under the map's `## Decisions so far` heading instead of appending to the end of the map (#1585).
  - No fork edits conflicted with or needed changes for this commit.
- Synced `vendor/pstack/` and `vendor/cursor-team-kit/` (`scripts/sync-pstack.sh main`) from `69cc683` (`0.15.51`) to `67f6abc` (`0.15.51`). Content unchanged, so routing, docs, and adapters still apply.
- Checked `vendor/mellamopablo/` (`f96531f`, already current), `vendor/vtrivedy` (`0bfbf8c`, already current), and `vendor/ui-diff` (`66454fb`, remote still returns `Repository not found`, unchanged).

## 2026-12-12

### Upstream and vendored sync

- Merged `upstream/main` at `26fa27a` (5 commits from `1fffdf0`).
  - `ask-matt` updates its intro count from two to three on-ramps (#1480). Resolved the conflict in `skills/engineering/ask-matt/SKILL.md` by keeping this fork's rewritten intro and `Choose the flow` table (which do not hardcode an on-ramp count).
  - Upstream reverted #1577 and added `.out-of-scope/doc-landing-flow.md` (#1578; net zero change to `domain-modeling`).
  - `tdd` adds the `Mock drift` anti-pattern bullet (#1580), auto-merged cleanly alongside the fork's `Stateful behavior` section.
  - Upstream made `AGENTS.md` the real instructions file and dropped the `CLAUDE.md` file/symlink (#1583). Resolved the modify/delete conflict by moving all fork instructions from `CLAUDE.md` into `AGENTS.md`, removing `CLAUDE.md`, and updating `scripts/check-fork.sh` to check `AGENTS.md`.
- Synced `vendor/pstack/` and `vendor/cursor-team-kit/` (`scripts/sync-pstack.sh main`) from `e8c120c` (`0.15.51`) to `69cc683` (`0.15.51`). Content unchanged, so routing, docs, and adapters still apply.
- Checked `vendor/mellamopablo/` (`f96531f`, already current), `vendor/vtrivedy` (`0bfbf8c`, already current), and `vendor/ui-diff` (`66454fb`, remote still returns `Repository not found`, unchanged).

## 2026-12-09

### Upstream and vendored sync

- Merged `upstream/main` at `1fffdf0` (2 commits from `b2fb441`), cleanly with no conflicts.
  - `.claude-plugin/marketplace.json` declares `version: "1.3.2"` and `scripts/sync-plugin-version.mjs` keeps both `plugin.json` and `marketplace.json` in sync on release (#1571).
  - `grilling` specifies that a session is done only after every fact is looked up (#1574).
  - No fork edits conflicted with or needed changes for these commits.
- Synced `vendor/pstack/` and `vendor/cursor-team-kit/` (`scripts/sync-pstack.sh main`) from `ecaecf2` (`0.15.51`) to `e8c120c` (`0.15.51`). Upstream content under `harness/pstack/claude-code` and `cursor-team-kit` is unchanged (metadata-only sync), so routing, docs, and adapters still apply. Moved the three `poteto-mode` fork adaptations from `8690a15` (inline worker guardrails in `SKILL.md` and `worker.md`, and skip-todolist guidance in `SKILL.md`) into `scripts/sync-pstack.sh` so syncs keep them automatically.
- Synced `vendor/mellamopablo/` (`scripts/sync-mellamopablo.sh main`) from `72199a8` to `f96531f` (`summarize-pr-tree: 098a0db`). `summarize-pr` now instructs agents to always put the summary link in the PR description (never in a comment) and permits posting on another author's PR when requested. No `ask-matt` routing or docs change needed.
- Checked `vendor/vtrivedy` (`0bfbf8c`, already up to date with `origin/HEAD`) and `vendor/ui-diff` (`66454fb`, remote still returns `Repository not found`, unchanged).

## 2026-12-08

### Upstream and vendored sync

- Merged `upstream/main` at `b2fb441` (4 commits from `c31e169`), cleanly with no conflicts.
  - `teach` removes the orphaned `GLOSSARY-FORMAT.md` and its stale reference in `LEARNING-RECORD-FORMAT.md` (#1565).
  - `setup-matt-pocock-skills` drops "and don't raise it" from the PR-request-surface line to avoid Snyk prompt-injection false positives on skills.sh (#1566).
  - `.out-of-scope/harness-name-collisions.md`, `docs/engineering/code-review.md`, and `docs/productivity/teach.md` recommend `"disableBundledSkills": true` in Claude Code for harness name collisions (#1567).
  - `setup-ts-deep-modules` enables `tsPreCompilationDeps: true` to catch type-only deep imports, ignores type-only cycles, and explains 0-module runs in its verify step (#1568).
  - The fork's existing edits in `docs/engineering/code-review.md` (separate review phase, background execution, and no-recursion guard) still match fork behaviour and stay.
- Synced `vendor/pstack/` and `vendor/cursor-team-kit/` (`scripts/sync-pstack.sh main`) from `ab87fbc` (`0.15.51`) to `ecaecf2` (`0.15.51`). Metadata-only sync. Content is unchanged, so routing, docs, and adapters still apply.
- Checked `vendor/mellamopablo/` (`scripts/sync-mellamopablo.sh main`). Already current at `72199a8`, with no changes.
- Upgraded `vendor/vtrivedy` submodule from `0632695` to `0bfbf8c`, adding `research-depth`, `research-figures`, and `research-writing`. Updated `CLAUDE.md`, `skills/engineering/ask-matt/SKILL.md`, and `docs/engineering/ask-matt.md`, and re-ran `scripts/link-skills.sh`.
- Checked `vendor/ui-diff` (`66454fb`). `https://github.com/imuratalpay/ui-diff.git` still returns `Repository not found`, so it stays unchanged.

## 2026-12-06

### Upstream and vendored sync

- Merged `upstream/main` at `c31e169` (14 commits from `58af1d7`).
  - `implement` fetches a ticket's spec along with the ticket (#1548).
  - `implement-spec` delegates all hands-on work, including debugging (#1556), and rewrites the PR body before marking it ready (#1546).
  - `domain-modeling` and `setup-matt-pocock-skills` frame `GLOSSARY-MAP.md` around bounded contexts instead of monorepo signals (#1550, #1551, #1552).
  - `grilling` drops the non-blocking subagent exploration wording (#1553), `handoff` dates the document and warns that claims may be stale (#1554), `improve-codebase-architecture` loads `domain-modeling` before grilling (#1539), `prototype` cuts branch summaries (#1545), `wayfinder` lets `prototype` define prototype tickets (#1549), `retro` scopes the style guide to steering files (#1547), `wizard` guards `tput dim` (#1540), and `scripts/check-frontmatter.mjs` builds the repo path with `fileURLToPath` (#1562).
  - Resolved the single conflict in `docs/engineering/implement.md` by taking upstream's "Read the ticket and its spec, if it has one" wording and keeping the fork's `state-modeling` step beside it.
  - Upstream landed the fork's `fileURLToPath` fix in `scripts/check-frontmatter.mjs`. The fork's remaining edits on upstream-owned files still match fork behaviour and stay.
- Synced `vendor/pstack/` and `vendor/cursor-team-kit/` (`scripts/sync-pstack.sh main`) from `aa9d1df` (`0.15.51`) to `ab87fbc` (`0.15.51`). Metadata-only sync. Content is unchanged, so routing, docs, and adapters still apply.
- Checked `vendor/mellamopablo/` (`scripts/sync-mellamopablo.sh main`). Already current at `72199a8`, with no changes.
- Checked submodules. `vendor/vtrivedy` (`0632695`) matches its remote `HEAD`. `vendor/ui-diff` (`66454fb`) could not be fetched because `https://github.com/imuratalpay/ui-diff.git` returned `Repository not found`, so it stays unchanged.

## 2026-12-04

### Upstream and vendored sync

- Merged `upstream/main` at `58af1d7`: `code-review` now reviews uncommitted work too (#1532), `implement-spec` comments the review reports on the PR (#1537), and `setup-matt-pocock-skills` points GitLab repos at `pr` for merge requests and stops listing the skills that read its config (#1530, #1535).
  - Resolved the conflict in `docs/engineering/code-review.md` by taking upstream's answer: the skill now sees staged, unstaged, and untracked changes, so the fork's "commit first" advice no longer applies.
  - Resolved the conflict in `docs/engineering/implement.md` by keeping the fork's question (`implement` does not run `code-review` in this fork) and dropping its stale reason that `code-review` could only see committed work.
  - The fork's remaining edits to `code-review` (separate review phase, background sub-agents, and the no-recursion line in both briefs) still match fork behaviour and stay.
- Synced `vendor/pstack/` (`scripts/sync-pstack.sh main`) from `ee0b0d8` (`0.15.50`) to `aa9d1df` (`0.15.51`):
  - New user-invoked `no-prose` skill audits agent-facing docs, rules, and skills, encodes enforceable claims as checks, and prunes the rest by blinded ablation. `poteto-help`, the pstack README, and `docs/guide/09-make-it-yours.md` gained matching entries, and the recipes now list `/reframe`.
  - The Eval playbook now preregisters variants and thresholds, pairs each variant with a control arm, runs `k >= 2` trials when variance could flip the verdict, swaps A/B order against position bias, and grades deterministically before any judge.
  - Added a `no-prose` row to the overlap table in `skills/engineering/ask-matt/PSTACK.md` (against `retro` and `writing-for-agents`) and to the route table in `docs/engineering/ask-matt.md`, and extended the cross-vendor judge limit to `no-prose`'s ablation in both. No name collision, no new Cursor names in `claude-code.md`, so both fork harness adapters (`dsh.md`, `pi.md`) and `scripts/sync-pstack.sh` need no change.
- Checked `vendor/mellamopablo/` (`scripts/sync-mellamopablo.sh main`): already current at `72199a8`, no changes.
- Checked the `vendor/ui-diff` (`66454fb`) and `vendor/vtrivedy` (`0632695`) submodules: both match their remote `HEAD`.

### Vendored cursor-team-kit skills and a scripted pstack sync

- `scripts/sync-pstack.sh` now also vendors every `cursor-team-kit` skill pstack names (currently `deslop`, `control-cli`, and `control-ui`) from the same `cursor/plugins` commit into `vendor/cursor-team-kit/`, with its MIT `LICENSE`. poteto-mode's `/deslop` and `control-*` steps now run in DSH and Pi instead of being skipped. `scripts/link-skills.sh` links them, and both fork adapters gained a row that maps them.
- `scripts/sync-pstack.sh` ends with a report against the committed tree: metadata-only or the changed paths, added and removed skills, and a `next:` list of the exact edits.
- `scripts/check-fork.sh` now fails when `claude-code.md` no longer matches the blob in a fork adapter's `aligned-with` comment (and prints the diff to port), when the `cursor-team-kit` pin differs from pstack's, when a `RENAMES` entry is missing from either adapter or `PSTACK.md`, and on broken relative links inside both vendored trees. The manual pstack checklist in `CLAUDE.md` now holds only the routing judgment the scripts cannot make.

## 2026-12-03

### Upstream and vendored sync

- Fetched `upstream/main`; it remains at `fe3b143`, already merged into local `main`, so no merge was needed.
- Synced `vendor/pstack/` (`scripts/sync-pstack.sh main`) from `43fc4fd` to `ee0b0d8`. Metadata-only sync: vendored content is unchanged and the version remains `0.15.50`, so existing `ask-matt` routing, docs, and DSH/Pi adapters still apply.
- Checked `vendor/mellamopablo/` (`MeLlamoPablo/skills`): already current at `72199a8`, no changes.
- Checked `vendor/ui-diff` submodule: already current at `66454fb`, no changes.

### Vendored vtrivedy/skills

- Pinned `vendor/vtrivedy` at `0632695da8402467388b3d1012b088b050592eca`. `scripts/link-skills.sh` links `eval-factory` and `theory-of-mind` locally, and `scripts/check-fork.sh` checks for duplicate names across all skill sources except `deprecated/`.
- Documented submodule setup in `CLAUDE.md` and added both skills to the `ask-matt` router and its docs.

## 2026-12-01

### Upstream and vendored sync

- Merged `upstream/main` at `fe3b143` (#1478, where upstream updated `implement` to commit before calling `code-review`). Resolved the conflict in `skills/engineering/implement/SKILL.md` by keeping this fork's separate optional review phase (matching `docs/engineering/implement.md`) and its `state-modeling` guidance.
- Synced `vendor/pstack/` (`scripts/sync-pstack.sh main`) from `8377190` (`0.15.49`) to `eb55343` (`0.15.50`): prose tightening and clarifications in `statechart/SKILL.md` (explicit `Open goal` outcome, color class list, copying Lake packages into a temporary folder) and `statechart/references/render.md` (placing `<style>` inside the root `<svg>` element). No entry points, skill names, behaviour, or adapter rows changed, so `ask-matt` routing, docs, and both fork harness adapters (`dsh.md`, `pi.md`) remain aligned with no edits needed.
- Re-synced `vendor/pstack/` (`scripts/sync-pstack.sh main`) from `eb55343` to `43fc4fd`. Metadata-only sync. Vendored content is unchanged and the version remains `0.15.50`, so existing `ask-matt` routing, docs, and DSH/Pi adapters still apply.
- Synced `vendor/mellamopablo/` (`scripts/sync-mellamopablo.sh main`): already current at `72199a8`, no changes.
- Checked `vendor/ui-diff` submodule: upstream remains at `66454fb`, no changes.

## 2026-11-30

### Upstream and vendored sync

- Merged `upstream/main` at `adadb05`. Added the experimental `perfect-docs` route to `ask-matt` without shipping the skill in the plugin. Refreshed the docs for replacing outdated ADRs, querying a GitHub map's own sub-issues, and omitting the `Parent` section for standalone tickets. The fork's `to-tickets` state-modeling guidance remains intact.
- Synced pstack to `8377190`. Only the pin changed; the vendored content remains at `0.15.49`, and its routing and harness adapters still apply.
- MeLlamoPablo/skills is already current at `72199a8`; the `ui-diff` submodule remains pinned at `66454fb`.

## 2026-11-29

### Upstream and vendored sync

- Fetched `upstream/main`; it remains at `bbadaa6`, already merged into local `main`, so no merge was needed.
- Synced `vendor/pstack/` (`scripts/sync-pstack.sh main`) from `b7b93c36be9bcc36a74db438e0fd385d660bc559` to `4d5593ed7f5d978ab643800443aad3d8c131d289`, upgrading `0.15.48` to `0.15.49`:
  - `statechart` now also compiles Lean 4 (`v4.34.1`) proofs (`scripts/lean/`, `--tactics`, plain-English `--view` modules with compiler-enforced soundness rules) into `lemmas.mmd` dependency flowcharts, `proof.mmd` proof trees, `report.md`, and `facts.json`, flagging `sorry`, failing steps, native code, and custom axioms, with matching Pele CSS classes in `references/render.md` and updated descriptions in `README.md`, `poteto-help`, and `docs/guide/06-verify-and-ship.md`.
  - Updated `skills/engineering/ask-matt/PSTACK.md` and `docs/engineering/ask-matt.md` to cover `statechart`'s Lean 4 proof charts. `skills/engineering/ask-matt/SKILL.md`, README summaries, `ask-matt/agents/openai.yaml`, both fork harness adapters (`dsh.md`, `pi.md`), and `scripts/sync-pstack.sh` rewrites remain aligned with no changes needed; skill names are unchanged so no relink is needed.
- Synced `vendor/mellamopablo/` (`scripts/sync-mellamopablo.sh main`): upstream commit remains `72199a8508b019c950c909a5b2a9906d5cfc452c`; recorded `summarize-pr-tree: e67dd4e2645aeeb3600eca7770d2b72bd44a8761` in `vendor/mellamopablo/UPSTREAM` and restored executable mode (`755`) on `vendor/mellamopablo/skills/summarize-pr/scripts/check-update.sh`.
- Checked `vendor/ui-diff` submodule: already up to date at `66454fb`.

## 2026-11-28

### Upstream and vendored sync

- Merged `upstream/main` at `bbadaa6`:
  - `to-tickets` (`skills/engineering/to-tickets/SKILL.md`) now writes the parent issue's title before its reference in a ticket's `## Parent` section (#1495). Clean merge with no conflicts; the fork's `state-modeling` additions remain intact and needed.
- Synced `vendor/pstack/` (`scripts/sync-pstack.sh main`): already at `0.15.48` (`b7b93c36be9bcc36a74db438e0fd385d660bc559`), no changes. Existing `ask-matt` routing, docs, and DSH/Pi adapters still apply.
- Synced `vendor/mellamopablo/` (`scripts/sync-mellamopablo.sh main`): already at `72199a8508b019c950c909a5b2a9906d5cfc452c`, no changes.
- Checked `vendor/ui-diff` submodule: already up to date at `66454fb` (`v2.1.0`).

## 2026-11-27

### Global agent instructions

- Added `global-agents/` (`dsh.md`, `pi-append-system.md`, `claude-code.md`, `codex.md`, `agy.md`, `home.md`, and `README.md`) to manage global instruction files for DSH, Pi, Claude Code, Codex, Antigravity (`agy`), and `~/AGENTS.md` in one place, aligned with the latest collaboration, bounded-retrieval, subagent, verification, and AstrLink rules while keeping harness-specific tool and memory adaptations.
- Added `scripts/link-agents.sh` (with `--dry-run` and `--check`, plus automatic `.bak-YYYYMMDD-HHMMSS` backups for existing regular files) and extended `scripts/check-fork.sh` and `CLAUDE.md` to validate and document the global rule mappings.

### Personal skills

- Added `skills/personal/seefs-mode/` (`SKILL.md` and `agents/openai.yaml`), a user-invoked personal working mode layered over `global-agents/` covering hard checkpoints, high-leverage framing, empirical debugging, sibling-sweep anti-recurrence, explicit-delegation propagation and model routing, and skill triggers; registered it in `skills/personal/README.md` and `skills/engineering/ask-matt/SKILL.md`.

### Upstream and vendored sync

- Fetched `upstream/main`; it remains at `6f7f783`, already merged into local `main`, so no merge was needed.
- Synced `vendor/pstack/` (`scripts/sync-pstack.sh main`): already at `0.15.48` (`b7b93c36be9bcc36a74db438e0fd385d660bc559`), no changes. Existing `ask-matt` routing, docs, and DSH/Pi adapters still apply.
- Synced `vendor/mellamopablo/` (`scripts/sync-mellamopablo.sh main`): already at `72199a8508b019c950c909a5b2a9906d5cfc452c`, no changes.
- Fast-forwarded `vendor/ui-diff` submodule from `3075b4c` to `66454fb` (`v2.1.0`): adds measured element changes separating causes from effects, verdict-first PR comments, local working-tree `check`, hover and focus state diffs, recorded flows, and single-component mode. Updated the `/ui-diff` summary in `skills/engineering/ask-matt/SKILL.md`.

## 2026-11-26

### Fork maintenance

- Extended `vendor/pstack/docs/harness/dsh.md` (and `skills/engineering/ask-matt/PSTACK.md`) to cover ACP CLI sessions hosted in DeepSeek Harness alongside native DSH sessions, mapping delegation, model discovery, worktree isolation, and resume to `dsh_agents` MCP tools (`list_providers`, `spawn_agent`, `send_message`, `read_agent_result`).
- Updated `scripts/check-fork.sh` to invoke `scripts/check-frontmatter.mjs`, check `vendor/ui-diff/skills/` for name collisions, and verify the vendored `summarize-pr` update hint.
- Updated `scripts/sync-mellamopablo.sh` (and `vendor/mellamopablo/skills/summarize-pr/SKILL.md`) to rewrite the global `npx skills update summarize-pr -g` hint to `scripts/sync-mellamopablo.sh main` (in the skills repo), avoiding conflicts with `scripts/link-skills.sh` symlinks.

### Upstream and vendored sync

- Merged `upstream/main` at `6f7f783`:
  - `domain-modeling` glossary format (`skills/engineering/domain-modeling/GLOSSARY-FORMAT.md`) now bolds other glossary terms referenced inside definitions so relationships are explicit (#1485). No conflicts and no fork-only overrides needed.
- Synced `vendor/pstack/` (`scripts/sync-pstack.sh main`) from `ca782ed8b3c2c521cead8e1720d55c3a5dbf2347` to `b7b93c36be9bcc36a74db438e0fd385d660bc559`. Metadata-only sync: vendored content is unchanged and the version remains `0.15.48`. Existing `ask-matt` routing, docs, and DSH/Pi adapters still apply.
- Synced `vendor/mellamopablo/` (`scripts/sync-mellamopablo.sh main`): already at `72199a8508b019c950c909a5b2a9906d5cfc452c`, no changes.

## 2026-11-25

### Upstream and vendored sync

- Committed the pending local `vendor/ui-diff` submodule (`3075b4c8bbbf1a352404829f84f64c26cba291e5`) and `vendor/mellamopablo/` integration before merging.
- Merged `upstream/main` at `d653911`:
  - Upstream adopted the quoted description fix in `skills/in-progress/software-factory/SKILL.md` (#1453), eliminating that fork-only diff.
  - Added upstream's `scripts/check-frontmatter.mjs`, `npm run check-frontmatter`, and `.github/workflows/check.yml` (#1455).
  - Refocused `skills/in-progress/chief-of-staff/SKILL.md` on delegating work to fresh subagents while keeping conversation in the main session, remembering lessons in a dated wiki, and offering environment or convention fixes only after friction (#1473, #1474). Resolved the merge conflict by keeping this fork's bucket-relative `../../engineering/*/SKILL.md` procedure paths (still needed because `scripts/link-skills.sh` symlinks into bucket subdirectories), removed the duplicate `chief-of-staff` line in `skills/in-progress/README.md`, and updated `ask-matt` and its docs to match.
- Synced `vendor/pstack/` (`scripts/sync-pstack.sh main`): already at `0.15.48` (`ca782ed8b3c2c521cead8e1720d55c3a5dbf2347`), no content changes. Existing routing, docs, and DSH/Pi adapters still apply.
- Synced `vendor/mellamopablo/` (`scripts/sync-mellamopablo.sh main`) from `55b29eef96f2797acd179b75dfe937806dc25494` to `72199a8508b019c950c909a5b2a9906d5cfc452c`. `summarize-pr` now checks updates via `scripts/check-update.sh`, treats PR text as untrusted data, clarifies `//!` page comments, and splits line-counting helpers into `scripts/shown-lines.mjs`. Existing `/summarize-pr` routing and docs still apply.

## 2026-11-24

### pstack sync

- Synced pstack from `cursor/plugins` at `ca782ed8b3c2c521cead8e1720d55c3a5dbf2347`, upgrading `0.15.42` to `0.15.48`. Added `/reframe` to the local pstack routes in `ask-matt` and its docs.
- Aligned the DeepSeek Harness and Pi adapters with the new worker kickoff and model defaults. Updated routing for `poteto-mode`, `architect`, and `reflect`.

## 2026-11-23

### Vendored `MeLlamoPablo/skills`

- Added `vendor/mellamopablo/` from [`MeLlamoPablo/skills`](https://github.com/MeLlamoPablo/skills) at commit `55b29eef96f2797acd179b75dfe937806dc25494` (`summarize-pr`), synced manually via `scripts/sync-mellamopablo.sh` with a pinned `vendor/mellamopablo/UPSTREAM` file and excluding upstream's `AGENTS.md`.
- Updated `scripts/link-skills.sh` to link `vendor/mellamopablo/skills/*` locally, `scripts/check-fork.sh` to check collisions, `UPSTREAM`, and `AGENTS.md` exclusion, and `CLAUDE.md` with the vendoring and sync checklist.
- Added `/summarize-pr` (local only) to `skills/engineering/ask-matt/SKILL.md` and `docs/engineering/ask-matt.md`.

## 2026-11-17

### Upstream and pstack sync

- Fetched `upstream/main`; it remains at `5863806`, already contained in local `main`, so no merge was needed.
- Synced pstack from `cursor/plugins` main at `bf0c7cd80abdbf7fe47b634978a7d1b4071f71a7`, upgrading `0.15.36` to `0.15.42`. `how` now uses one read-only exploration-and-explanation brief; `why` reads the introducing commits, PR discussions, and later changes before consulting other sources. Their old reference pipelines are removed, and playbooks trace code directly instead of routing through `how`.
- Default code roles now use Opus 5.5, the hardest tasks use Fable 5.2, and panels use Fable, Opus, and Gemini 4 Carbon. Setup recognizes old default pins and drops retired roles. Arena distinguishes model families from vendors and requires a judge from another vendor. Statechart improves nested Mermaid entries and reports SANY parse errors more clearly; `sharpen` asks for experiments to settle observable choices.
- Updated `ask-matt/SKILL.md`, `ask-matt/PSTACK.md`, and `docs/engineering/ask-matt.md` for the explanation/history routes, model-rule migration, and cross-vendor judge limit. The DSH adapter maps Fable families, vendor checks, and provider-qualified old rules; the Pi adapter explicitly skips a cross-vendor judge on its single session model. Existing local adapter and checker edits are retained. No global model rule was changed.
- README summaries and `ask-matt/agents/openai.yaml` still describe the same router scope, so they need no edit. Skill names and install paths are unchanged, so no relink is needed. The existing sync-script rewrites still apply. The new edits to upstream-owned router files remain fork-specific because they refer to the local vendored tree and its harness adapters.

## 2026-11-13

### Upstream sync

- Merged `upstream/main` at `5863806`: the software-factory vocabulary distinguishes tasks from CI jobs and workflows, and Explore tasks leave evidence on the ticket without pushing.
- Synced pstack from `cursor/plugins` main at `a5539b15a3d56e04992565aafee2b37051329ce3`. This is a metadata-only sync: the vendored content is unchanged and the version remains `0.15.36`.
- Existing `ask-matt` routing, docs, README summaries, and DSH/Pi adapters still apply because pstack's entry points, behaviour, and harness contract did not change. No skill links changed.
- Kept the fork's quoted `software-factory` description: its colon needs quoting for valid YAML. This parser fix remains suitable for upstream; no additional fork edits to upstream-owned files were needed.

## 2026-11-10

### pstack adapted for DeepSeek Harness

- Added the fork-owned `vendor/pstack/docs/harness/dsh.md` adapter: `Task` maps to `subagent` (fresh context, explicit delegation only), `AskQuestion` to `ask_user_question`, todolists to `todo_write`, `/loop` to `create_goal`, `resume` to `send_message`, and cloud workers to a git worktree passed as `cwd`. Per-role models map through `list_subagent_models`, so `setup-pstack` writes `~/.dsh/pstack-models.md` in DSH.
- Every pstack skill opener now links both the DSH and Pi adapters. `scripts/sync-pstack.sh` keeps both adapters across a sync and writes the new opener; `scripts/check-fork.sh` fails when an adapter or an opener link is missing.
- `ask-matt` (`SKILL.md`, `PSTACK.md`, docs page) and `state-modeling` name the DSH command syntax `/<name>` next to Pi's `/skill:<name>`.

## 2026-11-07

### Fork maintenance

- Restored upstream's descriptions for `tdd`, `diagnosing-bugs`, `code-review`, `codebase-design`, `domain-modeling`, `research` and `wizard`. The 2026-10-12 entry wrongly said these were unchanged: commit `86a9af5` had narrowed them, which dropped triggers such as "reports something broken" and "fix bugs test-first".
- Added `scripts/check-fork.sh`: plugin manifest, README and docs coverage, `ask-matt` routes for promoted and personal skills, relative links, em-dashes, and pstack name collisions.
- `CLAUDE.md` gains an "Upstream sync" procedure (merge, rerere, pstack sync, check, changelog) and drops the stale GPT Pro note from `personal/`.
- `.scratch/` is ignored.

### Paseo skills moved to `personal/`

- `paseo-artifacts` and `paseo-artifact` moved from `in-progress/` to `personal/`: they need Paseo, and the in-progress install command pointed at upstream, which lacks them.
- `paseo-artifact` renamed to `paseo-summary`, matching its `kind: summary` and no longer one letter away from `paseo-artifacts`. Fixed the broken inline code in `paseo-artifacts` step 1.

### `state-modeling`

- Charts are sized to the change: the reference drops the full checklist and completion list, and the risks step covers only edges the change can reach.
- Added guards (`[amount <= limit]`) to transitions and `[*]` terminal markers to the Mermaid example.
- Recommends pstack's user-invoked `statechart` model check when event interleavings decide correctness, without authorizing tool installs.

### `telegram-message`

- The length check counts UTF-16 code units, as Telegram does, so emoji-heavy messages no longer pass locally and fail remotely.

## 2026-11-06

### `ask-matt` routes into pstack

- Added a flow choice table and `ask-matt/PSTACK.md`, which maps entry points, overlaps (`tdd`/`pstack-tdd`, `teach`/`pstack-teach`, review, design, state) and Pi runtime limits, and defers the full catalogue to `poteto-help`.

## 2026-11-04

### Vendored pstack for Pi

- Added `vendor/pstack/` from `cursor/plugins` (`harness/pstack/claude-code`) with a Pi adapter, and `scripts/sync-pstack.sh`, which renames colliding skills and rewrites commands. `link-skills.sh` links the vendored skills.
- The sync defaults to the commit pinned in `vendor/pstack/UPSTREAM` and drops the `statechart` test corpora the runtime never loads (2026-11-07).

### Added Paseo artifact skills

- Added `paseo-artifacts` (model-invoked, registers files in the Artifacts collection) and `paseo-artifact` (user-invoked, writes a goal's summary Artifact).

## 2026-10-12

### Removed the Paseo picker field

- Removed `metadata.paseo` from every `SKILL.md`, dropping empty `metadata` blocks and preserving other metadata.
- Removed the picker-line requirement from `CLAUDE.md` (also linked as `AGENTS.md`) and the picker-line vocabulary from `GLOSSARY.md`.
- Skill behavior is unchanged by this removal. (Correction, 2026-11-07: commit `86a9af5` also narrowed seven skill descriptions; see that entry.)

## 2026-10-09

### Removed `call-kami`

- Deleted `skills/personal/call-kami/`. `ask-matt` and `skills/personal/README.md` no longer route to it.
- Existing dossiers under `~/Library/Application Support/call-kami` were left in place.

### Removed `translate`

- Deleted `skills/productivity/translate/`. Removed it from `ask-matt`, both READMEs, and `.claude-plugin/plugin.json`.
- Left `docs/productivity/translate.md` in place and marked it archived. No replacement.

## 2026-09-29

### Paseo picker line

- Added `metadata.paseo` to each skill's `SKILL.md` for a short Chinese picker line. This field was removed on 2026-10-12.

## 2026-09-03

### Align the fork with upstream conventions

- Every hook into `state-modeling` (`grill-with-docs`, `to-spec`, `to-tickets`,
  `implement`, `tdd`, `diagnosing-bugs`) now uses the Skill tool convention from
  `.agents/invocation.md`, skips the call when the spec or context already
  carries the chart, and shares one short trigger phrase instead of six copies
  of the full list. `tdd` gets its seam section back in one piece.
- `state-modeling` says where its chart lives (the driving skill's artifact,
  never a file of its own) and hands "does this feel right?" to `prototype`;
  its reference drops the stale PRD wording. The `to-spec` and `to-tickets`
  template sections read as omit-when-not-stateful placeholders.
- Docs pages for `state-modeling` and `translate` follow
  `.agents/writing-docs.md`: no install block or source link, common questions,
  dictionary links, fork URLs for repo links. The `implement`, `tdd`,
  `grill-with-docs`, and `diagnosing-bugs` pages now mention the hook.
- `ask-matt` maps `call-kami` and labels both personal skills as personal.
- Em-dashes removed from every fork-owned file; `translate` drops the `原文`
  echo past its long-text threshold.
- `telegram-message`: `send.py` runs on the macOS system Python 3.9
  (`from __future__ import annotations`, `socket.timeout`), accepts `export`
  and quoted lines in its env file, and the skill states the 4,096-character
  limit. `CLAUDE.md`/`AGENTS.md` document the `personal/` bucket.

## 2026-08-12

### Added `telegram-message`

- Added a model-invoked personal utility that sends any user-requested message
  to Seefs through Telegram. The explicit request is its only trigger.
- Bundled a dependency-free Python sender for Telegram Bot API
  `sendMessage` with HTML formatting; credentials stay in `TELEGRAM_BOT_TOKEN` and
  `TELEGRAM_ADMIN_ID`.
- Added the private messaging utility to `ask-matt`.

## 2026-08-10

### Split review from `implement`

- Removed the single forced `/code-review` step from `implement`; the rest of
  the implementation prompt is unchanged.
- Kept `code-review` as a separate, optional phase after the implementation
  commit, preferably run in a fresh session against the branch point.

## 2026-07-30

### Added `call-kami`

- Imported the locally installed `deep-think-brief` as
  `skills/personal/call-kami/`, the maintained source of truth for this
  user-invoked, local-only skill.
- Reworked the outbound artifact into a durable, comprehensive GPT Pro dossier
  with environment snapshots, evidence IDs, provenance, explicit omissions,
  stable redaction, and a separate cover prompt for manual upload.
- Added a return workflow that checks GPT Pro's claims against the dossier and
  current local evidence before any recommendation is used.

## 2026-07-26

### Added `translate`

- Added a user-invoked productivity skill at `skills/productivity/translate/`
  for 信达雅-standard translation with glossary binding, register control, and
  translator's notes.
- Worked examples live in `skills/productivity/translate/EXAMPLES.md` behind a
  context pointer.
- Wired the promoted-skill surfaces: plugin manifest entry, top-level README
  entry, productivity README entry, `/ask-matt` Standalone entry, and the
  human-facing docs page.

## 2026-07-06

### Added `state-modeling`

- Added a model-invoked engineering skill at
  `skills/engineering/state-modeling/` for clarifying lifecycle, status, and
  workflow behavior before implementation.
- Kept the reusable state-machine checklist in
  `skills/engineering/state-modeling/STATE-MODEL.md`; other skills call
  `/state-modeling` instead of copying the checklist.
- Wired `/state-modeling` into `/implement`, `/tdd`, `/to-spec`, `/to-tickets`,
  `/grill-with-docs`, `/diagnosing-bugs`, and `/ask-matt`.
- Added the promoted-skill surfaces: plugin manifest entry, top-level README
  entry, engineering README entry, and human-facing docs page.
- Left deprecated, misc, personal, and in-progress skills unchanged.
