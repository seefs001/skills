# Routing into pstack

This branch connects the repo's main flow to its locally linked pstack skills. It keeps the cross-family choices here and leaves the full pstack catalogue with [poteto-help](../../../vendor/pstack/skills/poteto-help/SKILL.md). The [poteto-mode skill](../../../vendor/pstack/skills/poteto-mode/SKILL.md) owns playbook selection and steps. Read the source for the selected route before making a recommendation; reading it does not start a workflow.

## Availability, DeepSeek Harness, and Pi

pstack is vendored under `vendor/pstack/` and linked locally by [link-skills.sh](../../../scripts/link-skills.sh). It is not part of this repo's promoted Claude Code plugin. The `cursor-team-kit` skills pstack names (such as `/deslop`) are vendored beside it in `vendor/cursor-team-kit/` and linked the same way. Resolve these links from this file's real directory; if this installation lacks the vendored tree, check the installed skill directories before calling a skill unavailable. User-invoked skills can be installed without appearing in the model's injected skill list.

Before describing pstack's execution capabilities, read the adapter for the current harness: the [DeepSeek Harness adapter](../../../vendor/pstack/docs/harness/dsh.md) or the [Pi adapter](../../../vendor/pstack/docs/harness/pi.md). In both:

- The local names are `pstack-tdd` and `pstack-teach`; `tdd` and `teach` still mean this repo's skills.
- Start each subagent with a fresh context window; if you handle a review brief yourself on the session model, do not promise independent multi-model review.
- Cursor-only steps follow the adapter's skip rules. A route does not authorize Git writes, external writes, global configuration changes, or new tests; apply the user's rules before executing any skill.

They differ here:

| | DeepSeek Harness | Pi |
| --- | --- | --- |
| Command syntax | `/<name>` | `/skill:<name>` |
| Delegated workers | `subagent` in native DSH, or `dsh_agents` `spawn_agent` in ACP sessions hosted in DSH, each with a fresh context window | Paseo agents with fresh context windows |
| Per-role models | `subagent` and `spawn_agent` take a provider, model, and effort, so `setup-pstack` can write `~/.dsh/pstack-models.md`. It is optional for choosing a route. | None: every step runs on the session model, and `setup-pstack` is not a prerequisite. |

Arena's cross-judge and the judge in `no-prose`'s ablation need a model from another vendor, not merely another family: Fable and the other Claude models are one vendor. A DSH seat that falls back to the session model uses that model's actual family and vendor. Pi cannot supply an independent cross-vendor judge on its single session model. Read `setup-pstack` for the current defaults and old-rule migration; a sync does not rewrite the user's model rule.

## Choose an entry

| The user needs | Recommend |
| --- | --- |
| A concrete task driven by a playbook, with a goal and an observable completion check | [poteto-mode](../../../vendor/pstack/skills/poteto-mode/SKILL.md). It selects the playbook and sends large or cross-cutting work to `figure-it-out`; do not copy its steps into this router or prepend the whole spec-and-issues flow. |
| Help with pstack setup, cost, playbooks, or a run that went wrong | [poteto-help](../../../vendor/pstack/skills/poteto-help/SKILL.md). If the current question is already specific, read its relevant sources and answer now instead of sending the user through another router just to repeat the question. |
| Expert terms for what the user is building, especially when a vague description could name different problems | [reframe](../../../vendor/pstack/skills/reframe/SKILL.md). It starts with the user's files and description, checks real examples, and rewrites the description. Use the main flow when the user wants an interview that settles and records project-specific decisions. |
| A walkthrough of how existing code works | [how](../../../vendor/pstack/skills/how/SKILL.md). It uses one read-only exploration-and-explanation brief, not a multi-explorer pipeline. |
| The recorded reason for a design or later change | [why](../../../vendor/pstack/skills/why/SKILL.md). It starts with the introducing commits and PR discussions and their later changes, then uses other sources if that trail is thin. It no longer launches a per-source investigator panel. |
| One focused capability rather than a whole execution flow | Use the overlap table below, or consult poteto-help's **Pick a skill** table and read the selected skill. |

The main flow remains the route for an interview, durable domain decisions, and work organised as a spec and issues. When the user explicitly chooses pstack to execute a settled issue or spec, carry that artifact and its acceptance criteria into the prompt. `implement` and `poteto-mode` are alternative drivers for that task, not mandatory consecutive steps.

## Overlap boundaries

These are choices by deliverable, not aliases. Follow each link before describing its behaviour.

| Need | This repo | pstack |
| --- | --- | --- |
| Test-first work | [tdd](../tdd/SKILL.md) is the general red-green discipline at agreed seams. | [pstack-tdd](../../../vendor/pstack/skills/pstack-tdd/SKILL.md) targets a bug with a cheap regression check and falls back to an executable repro when a test is impractical. Neither overrides the user's test policy. |
| Learning | [teach](../../productivity/teach/SKILL.md) maintains a multi-session learning workspace. | [pstack-teach](../../../vendor/pstack/skills/pstack-teach/SKILL.md) explains an existing change or subsystem, combining how it works with why it has that shape. |
| Review | [code-review](../code-review/SKILL.md) checks a diff against standards and its originating spec. | [interrogate](../../../vendor/pstack/skills/interrogate/SKILL.md) tries to break a change or design and keeps only findings demonstrated by a run. [blast-radius](../../../vendor/pstack/skills/blast-radius/SKILL.md) checks consequences outside the diff and proves the facts its safety depends on. |
| Module design | [codebase-design](../codebase-design/SKILL.md) supplies deep-module vocabulary and interface discipline. | [architect](../../../vendor/pstack/skills/architect/SKILL.md) traces the affected systems, compares two design sketches (or uses `arena` for large or contested designs), then implements. Recommend `with checkpoint` when the user wants to approve the design before code changes. |
| Stateful behaviour and proofs | [state-modeling](../state-modeling/SKILL.md) defines the smallest chart for the change within the current flow, and recommends `statechart` when event interleavings decide correctness. | [statechart](../../../vendor/pstack/skills/statechart/SKILL.md) checks a TLA+ model (with paths to rule violations) or a Lean 4 (`v4.34.1`) proof (lemma dependencies and proof trees flagging unproven gaps, failing steps, native code, and custom axioms). It is not a synonym for drawing a state diagram, and its first run can require tool installation. |
| Reusable evidence from the real app | Existing project verification commands remain the first choice. | [create-verification-skill](../../../vendor/pstack/skills/create-verification-skill/SKILL.md) builds a project-local skill for launching, driving and observing the app when that reusable workflow is missing. |
| Agent-facing prose | [retro](../retro/SKILL.md) reviews one session and proposes environment changes, including moving steering text into checks and flagging instructions that change nothing. [writing-for-agents](../../productivity/writing-for-agents/SKILL.md) shapes a skill or `AGENTS.md` while you write it. | [no-prose](../../../vendor/pstack/skills/no-prose/SKILL.md) audits existing docs, rules, and skills top-down. It replaces enforceable claims with code, types, lints, or tests, deletes prose that restates them, and runs a blinded ablation (three replicates for each of three conditions) on what survives. It edits and deletes files, and its new checks still follow the user's test policy. |

For the rest of pstack, including `recall`, `ketchup`, `arena`, `swarm`, `reflect` (transcript lessons proposed as edits to existing skills), writing skills and `principle-*`, use poteto-help's map rather than maintaining another catalogue here. Playbooks belong to `poteto-mode`; they are not separate slash commands.

## Recommendation

Give one next command, why it fits the requested deliverable, and any permission or runtime limitation that changes what the user will get. When comparing close alternatives, name the decisive difference. Then stop; the user chooses whether to run it.
