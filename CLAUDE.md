Skills are organized into bucket folders under `skills/`:

- `engineering/`: daily code work
- `productivity/`: daily non-code workflow tools
- `misc/`: kept around but rarely used, not promoted
- `in-progress/`: beta: public on purpose, feedback wanted, not shipped in the plugin
- `deprecated/`: no longer used
- `personal/`: fork-only, tied to Seefs' own setup (Telegram, working mode); not promoted, linked locally by `scripts/link-skills.sh`

Every skill in `engineering/` or `productivity/` (the **promoted** buckets) must have a reference in the top-level `README.md` and an entry in `.claude-plugin/plugin.json`'s `skills` array (the Claude Code plugin ships exactly the promoted set). Skills in `misc/`, `in-progress/`, `deprecated/`, and `personal/` must not appear in either.

Install commands are copied verbatim from [.agents/install-block.md](./.agents/install-block.md). `.claude-plugin/marketplace.json` is the repo's own marketplace. Every agent except Claude Code installs from it to get automatic updates, and Claude Code uses `claude-plugins-official`. Run `claude plugin validate . --strict` after touching either manifest. [ADR 0002](./.agents/adr/0002-ship-as-a-claude-code-plugin.md) records why.

Each skill entry in the top-level `README.md` must link the skill name to its `SKILL.md`.

Each bucket folder has a `README.md` that lists every skill in the bucket with a one-line description, with the skill name linked to its `SKILL.md`. The promoted buckets' `README.md`s and the top-level `README.md` group entries into **User-invoked** and **Model-invoked**; non-promoted bucket `README.md`s (`misc/`, `in-progress/`, `personal/`) use a flat list.

Skills in `engineering/` and `productivity/` also have a human-facing docs page at `docs/<bucket>/<skill-name>.md` (the docs tree mirrors those two bucket folders under `skills/`). The published URL is `https://aihero.dev/skills-<skill-name>` regardless of bucket: the docs path is repo organisation only. When you add, rename, or change the behaviour of a skill in `engineering/` or `productivity/`, create or re-sync its docs page following [.agents/writing-docs.md](./.agents/writing-docs.md). A finished page carries four sections: **What it does**, **When to reach for it**, **Common questions**, and **It's working if**. `writing-docs.md` holds the template, the section order, and where to hunt for the questions. Skills in the non-promoted buckets (`misc/`, `in-progress/`, `deprecated/`, `personal/`) get **no** docs page. The one exception is a promoted skill removed outright: its page stays, marked archived (see `writing-docs.md`).

Every `SKILL.md` is either user-invoked (`disable-model-invocation: true` plus `policy.allow_implicit_invocation: false` in `agents/openai.yaml`, reachable only by the human) or model-invoked (model- or user-reachable). See [.agents/invocation.md](./.agents/invocation.md).

[`ask-matt`](./skills/engineering/ask-matt/SKILL.md) is the router that maps every user-reachable skill and how they relate. The same trigger that re-syncs a docs page applies to it: whenever you add, rename, remove, or change how a user-reachable skill fits the flows, re-read `ask-matt`'s `SKILL.md` and update it so the map stays accurate: a new skill it never mentions, or a stale one it still routes to, is a router that lies. `personal/` skills are mapped too, labelled `(personal)` so a plugin user knows the route is not shipped to them.

To (re)link every skill outside `deprecated/` and `misc/` into the local harness skill directories (`~/.claude/skills`, `~/.agents/skills`), run `scripts/link-skills.sh`. Each entry is a symlink into this repo, so a `git pull` keeps installed skills current; re-run the script after adding, removing, or renaming a skill.

Fork-only global agent instruction files for Seefs' local harnesses (DSH, Pi, Claude Code, Codex, Antigravity, and `~/AGENTS.md`) live under [`global-agents/`](./global-agents/README.md), outside `skills/` and excluded from the plugin. Keep harness-specific filenames there (never `AGENTS.md`, `CLAUDE.md`, or `GEMINI.md`) so harnesses working inside this repo do not auto-load them. Run `scripts/link-agents.sh` to symlink them into `$HOME` (`--dry-run` to preview, `--check` to verify).

No em-dashes anywhere in this repo's prose (`SKILL.md` files, docs, `README.md`, `CHANGELOG.md`, ADRs, changesets, code comments). Where a sentence reaches for one, rewrite it instead with a comma, colon, period, parentheses, or a conjunction, whichever the sentence actually wants; never do a blind character substitution.

Every skill that dispatches a subagent says to start it with a fresh context window. Some harnesses (Codex, for one) fork the parent conversation by default, and a fork inherits the parent's context, which is what the subagent was meant to escape.

## Agent skills

### Vendored ui-diff

`vendor/ui-diff/` is a pinned Git submodule, linked locally and not shipped in the plugin. After cloning or pulling, run `git submodule update --init -- vendor/ui-diff` before `scripts/link-skills.sh`.

### Vendored vtrivedy/skills

`vendor/vtrivedy/` is a pinned Git submodule of [`vtrivedy/skills`](https://github.com/vtrivedy/skills). Its skills (`eval-factory` and `theory-of-mind`) are linked locally and do not ship in the plugin. After cloning or pulling, run `git submodule update --init -- vendor/vtrivedy` before `scripts/link-skills.sh`.

### Vendored MeLlamoPablo/skills

`vendor/mellamopablo/` is a vendored copy of [`MeLlamoPablo/skills`](https://github.com/MeLlamoPablo/skills) (currently `summarize-pr`), linked locally and not shipped in the plugin. Sync it by hand, in the same session as every `upstream` (mattpocock/skills) sync:

1. Run `scripts/sync-mellamopablo.sh` (pass `main` to upgrade; no argument re-syncs the commit pinned in `vendor/mellamopablo/UPSTREAM`). It replaces `vendor/mellamopablo/`, drops `.git`, `node_modules`, and upstream's `AGENTS.md` (which carries upstream-only auto-commit instructions), rewrites global `npx skills update` hints to `scripts/sync-mellamopablo.sh main`, and updates `vendor/mellamopablo/UPSTREAM`.
2. Run `scripts/check-fork.sh`; it checks for duplicate names across repo-owned and vendored skills, verifies `vendor/mellamopablo/AGENTS.md` is absent, checks `UPSTREAM` and the adapted update hint, and runs `scripts/check-frontmatter.mjs`. Review `git diff vendor/mellamopablo`.
3. If skills or behaviour change, update `skills/engineering/ask-matt/SKILL.md` and `docs/engineering/ask-matt.md`, and re-run `scripts/link-skills.sh` if skill names changed.

### Vendored pstack

`vendor/pstack/` is upstream pstack's Claude Code tree (`cursor/plugins`, `harness/pstack/claude-code`), adapted for DeepSeek Harness (DSH) and Pi. Sync it by hand, in the same session as every `upstream` (mattpocock/skills) sync:

1. Run `scripts/sync-pstack.sh`. It replaces `vendor/pstack/`, keeps the fork-owned adapters `docs/harness/dsh.md` and `docs/harness/pi.md`, renames colliding skills (`tdd` to `pstack-tdd`, `teach` to `pstack-teach`), and points every skill at both fork adapters instead of the Claude Code one.
2. Run `scripts/check-fork.sh`; it checks the name collisions and leftover Claude Code openers below, plus the bucket rules above. Then review `git diff vendor/pstack`. Check that:
   - no skill still opens with "In Claude Code, read the Claude Code adapter" (`rg -l 'In Claude Code, read \[the Claude Code adapter' vendor/pstack/skills` prints nothing; `poteto-help` mentions the adapter in its install notes, which is fine);
   - no new skill name collides with one under `skills/` (compare `ls vendor/pstack/skills` with this repo's skill names). Add any collision to `RENAMES` in the script and re-run;
   - `docs/harness/dsh.md` and `docs/harness/pi.md` each still cover every row of `docs/harness/claude-code.md`. When upstream adds a Cursor name, tool, or field, add the matching DSH and Pi rows by hand.
3. Edit vendored files by hand only for adaptations the script cannot express, and move each repeatable one into the script so the next sync keeps it.
4. If pstack content changes, complete the related integration updates in the same session. Replacing `vendor/pstack/` alone does not complete the sync:
   - Read the changed skills, playbooks, and guide pages. Check them against `poteto-help`, `poteto-mode`, and both fork adapters. Update `skills/engineering/ask-matt/SKILL.md` and `skills/engineering/ask-matt/PSTACK.md` wherever entry points, names, behaviour, overlaps, or runtime limits have changed.
   - Re-sync `docs/engineering/ask-matt.md` when its routing advice changes. Update the README summaries and `ask-matt/agents/openai.yaml` when their descriptions are affected. Keep the fork adapters and sync-script rewrites aligned as required by steps 2 and 3.
   - Report what changed and which related files were updated. If no related edit is needed, explain why the existing routing, docs, and adapter still apply.

If only the source commit or version in `vendor/pstack/UPSTREAM` changes and the content is identical, report a metadata-only sync; do not force unrelated edits.

Vendored skills sit outside the bucket rules above (no individual README entries, plugin.json entries, or docs pages). `ask-matt` routes into pstack through its [pstack branch](./skills/engineering/ask-matt/PSTACK.md); `poteto-help` owns the detailed pstack map. `scripts/link-skills.sh` links them locally and skips any name this repo already owns.

### Upstream sync

Merge `upstream/main` into `main`; never rebase the published branch. Keep `git config rerere.enabled true` so recurring conflict resolutions replay. After each merge: run the `pstack` and `MeLlamoPablo/skills` syncs above, run `scripts/check-fork.sh`, and add a `FORK-CHANGELOG.md` entry. For each fork edit to an upstream-owned file, ask whether it is still needed or could go upstream; the fewer, the cheaper every merge.

### Triage labels

Canonical names, unchanged. See `docs/agents/triage-labels.md`. Issues are judged against [`SCOPE.md`](./SCOPE.md).
