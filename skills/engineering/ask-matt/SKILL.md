---
name: ask-matt
description: Ask which skill or flow fits your situation, including this fork's locally linked pstack skills.
disable-model-invocation: true
---

# Ask Matt

You don't remember every skill, so ask.

Recommend the next skill or flow and stop. Reading its instructions to check a recommendation does not mean running them. Give the next command in the current harness's syntax; in DeepSeek Harness, use `/<name>`; in Pi, use `/skill:<name>`.

Before stating what a skill does or recommending a step be skipped, read that skill's SKILL.md: the summaries here are for orientation only.

A **flow** is a path through the skills. The **main flow** below follows an idea through spec, issues and implementation. This fork also links pstack locally, with its own task-driven flow and specialist skills.

## Choose the flow

| Situation | Route |
| --- | --- |
| Clarify an idea, preserve decisions, or build through a spec and issues | The main flow below, or its on-ramps |
| Use pstack, or let a playbook drive a concrete task from goal to verification | Read [PSTACK.md](PSTACK.md) for the pstack branch |
| Name a problem you can't describe precisely yet, explain an existing subsystem, recover why a design changed, probe breakage beyond a diff, or create a reusable app-verification skill | Read [PSTACK.md](PSTACK.md) for pstack's specialist routes |
| Compare a pstack skill with a skill below, including the two TDD or teaching skills | Read [PSTACK.md](PSTACK.md) for the overlap boundaries |

Respect a flow the user already chose. When both fit, keep the active flow, or use the main flow below if none is active. A settled spec can be input to pstack, but recommend one execution flow at a time rather than stacking both around the same task.

## The main flow: idea → ship

The route most work travels. You have an idea and want it built.

1. **`/grill-with-docs`** sharpens the idea by interview. Start here whenever you are **working in a working directory**: it's stateful, retaining what it learns in `GLOSSARY.md` and ADRs. (No working directory? Use `/grill-me` instead, covered under Standalone. Both run the same `/grilling` primitive; `grill-with-docs` is the one that leaves a paper trail, which makes it the better of the two whenever a repo is there to leave it in.)
2. **Branch: can you settle every question in conversation?** If a question needs a runnable answer (state, business logic, a UI you have to see), detour through a prototype, bridged by **`/handoff`** in both directions (a prototype lives in its own directory, which is exactly what `/handoff` is for; see Phase boundaries):
   - **`/handoff`** out, then open a fresh session against that file,
   - **`/prototype`** to answer the question with throwaway code,
   - **`/handoff`** back what you learned, and reference it from the original idea thread.
3. **Branch: is this a multi-session build?**
   - **Yes** → **`/to-spec`** (turn the thread into a spec), then **`/to-tickets`** to split it into tracer-bullet tickets, each declaring its **blocking edges**. Then work the tickets one of two ways:
     - **`/implement`** per ticket, **`/clear`ing context between each one**. On a local tracker that's one file per ticket under `.scratch/<feature>/issues/`, worked blockers-first by hand; on a real tracker the edges become native blocking links, so any ticket whose blockers are done can be grabbed. Each run needs only its ticket and the spec, so the last one's context is disposable.
     - **`/implement-spec`** for the whole spec in one run. It reads the tickets as a **task graph**, runs implementer subagents across the ready **frontier** in parallel, and lands everything on one **integration branch**. Reach for it when you'd rather orchestrate the build than drive each ticket yourself.
   - **No** → **`/implement`** right here, in the same context window.

   **`/implement`** builds each issue by driving **`/tdd`** internally (one red-green slice at a time), then commits. Review is a separate phase: when you want it, start a fresh session after the commit and run **`/code-review`** against the branch point. `/implement-spec`'s implementers each drive `/tdd`, and it runs one `/code-review` over the integration branch. Reach for **`/tdd`** on its own when you just want to build a concrete behaviour test-first without a full spec, and **`/code-review`** on its own whenever you want to review a branch or PR against a fixed point.

   When the work goes up as a pull request, **`/pr`** shapes the body: the smallest visual that shows the change, before/after evidence that it works, and a one-way or two-way door call. It's model-invoked, so the agent reaches for it whenever it writes a PR.

4. **`/retro`** closes the loop. After a build, and especially one that went sideways, it looks back over the session and suggests changes to the agent's **environment**, not the code: navigation pointers, automated checks, the coding standards `/code-review` enforces, steering files, tooling. Mechanical mistakes become deterministic checks; judgement calls become coding standards. The next build then starts from a better environment.

### Context hygiene

Keep steps 1–3 in **one unbroken context window** (don't compact or clear until after `/to-tickets`) so the grilling, spec, and tickets all build on the same thinking. Each `/implement` then starts fresh, working from the ticket and its spec. Run `/retro` in the session it's looking back on, before you clear; after clearing, point it at that session's log instead.

The limit on this is the **[smart zone](https://www.aihero.dev/ai-coding-dictionary/smart-zone)**: the window (~150k tokens on state-of-the-art models) within which the model still reasons sharply. If a session approaches it before `/to-tickets`, don't push on degraded; `/compact` at the nearest phase boundary and carry on (see Phase boundaries).

## On-ramps

A starting situation that generates work, then merges onto the main flow.

- **Bugs and requests piling up** → **`/triage`**. It moves issues through triage roles and produces agent-ready issues, which **`/implement`** later picks up.

  Triage is only for issues **you didn't create**: bug reports, incoming feature requests, anything that arrives raw. Tickets that `/to-tickets` produced are already agent-ready, so **don't triage them**.

- **Something's broken** → **`/diagnosing-bugs`**. For the hard ones: the bug that resists a first glance, the intermittent flake, the regression that crept in between two known-good states. It refuses to theorise until it has a **tight feedback loop** (one command that already goes red on *this* bug), then fixes with a regression test. Once the fix is in, run **`/retro`** in the same session to ask what would have prevented the bug; where the real finding is that there's no good seam to lock it down, that's a job for **`/improve-codebase-architecture`**.

- **A huge, foggy effort: a greenfield project or a huge feature build, too big for one session** → **`/wayfinder`**, the most cognitively demanding flow here. When the way from here to the destination isn't visible yet, it charts a **shared map** of **decision tickets** on the issue tracker and resolves them one at a time, producing **decisions, not deliverables**, until the fog is pushed back and the way is clear. Where **`/grill-with-docs`** sharpens an idea you can hold in one session, wayfinder is for the idea you can't, and it's slower and denser, so save it for exactly that, never a well-scoped feature.

  When the map clears, **it hands off, it doesn't build**: merge onto the main flow at **`/to-spec`**, which collapses the map's linked decisions into a buildable plan, then `/to-tickets` and `/implement` as usual. Looping the map straight into `/implement` skips that collapse and throws the linked detail away, so go straight to `/implement` only when the effort turned out genuinely small.

## Codebase health

Not feature work, just upkeep.

- **`/improve-codebase-architecture`** runs whenever you have a spare moment to keep the codebase good for agents to operate in. It surfaces **deepening opportunities**; picking one _generates an idea_ you can take into the main flow at `/grill-with-docs`. It's the survey that finds the candidates; **`/codebase-design`** (below) is the bench you design the chosen one on.

## Vocabulary underneath

Three model-invoked references run *beneath* the other skills, each the single source of truth for its vocabulary. Reach for them directly when the **words**, not the process, are the problem; or let the skills above pull them in.

- **`/domain-modeling`**: sharpen the project's *domain* language: challenge a fuzzy term, resolve an overloaded word ("account" doing three jobs), record a hard-to-reverse decision as an ADR. It's the active discipline `/grill-with-docs` drives to keep `GLOSSARY.md` a clean glossary.
- **`/state-modeling`**: pin down a *lifecycle* before code touches it with the smallest chart the change needs: states, events, legal and invalid transitions, and invariants. When concurrent, retried, or late events decide correctness, it recommends pstack's optional `/statechart` model check (see [PSTACK.md](./PSTACK.md)). Reach for it when a status field, workflow, queue, or job is in play; `/grill-with-docs`, `/to-spec`, `/to-tickets`, `/implement`, `/tdd`, and `/diagnosing-bugs` pull it in themselves when the work is stateful.
- **`/codebase-design`** is the deep-module vocabulary (module, interface, depth, seam, adapter, leverage, locality) for designing a module's *shape*: a lot of behaviour behind a small interface at a clean seam. `/tdd` and `/improve-codebase-architecture` both speak it.

## Phase boundaries

A **phase** is a chunk of work inside a session: the grilling, the implementation, the QA. At the **boundary** between two of them you have five options, and picking between them is the fuzziest decision in this whole map:

- **Continue**: stay put. Costs nothing, loses nothing.
- **`/clear`**: empty the window, when nothing here matters to what's next.
- **`/handoff`** writes a portable markdown file. Narrow: only for a **new harness**, a **new directory**, a **colleague**, or forking a side task **mid-phase**. What it buys is portability.
- **Subagent**: send a tightly-scoped task to its own window and get a report back.
- **`/compact`** compresses this context and seeds a fresh session with it. The **default**, at the bottom of the tree rather than the first reach.

Read [PHASE-BOUNDARIES.md](PHASE-BOUNDARIES.md) for the ordered tree: the five questions, the reasoning behind each branch, and why the primary-source cost makes **Continue** the one to rule out first. Make the decision **at** a boundary; mid-phase, continue or split the rest into subagents.

## Standalone

Off the main flow entirely.

- **`/perfect-docs`** (experimental, not shipped in the plugin): design or audit a library docs site. Use it to plan a quick start per mode, decide what belongs in Learn, Guides, or Reference, and check examples and export coverage against the source.
- **`/ui-diff`** (local only): compare a frontend change against its base (routes, hover/focus/open states, recorded flows, or single components) with measured element changes, before/after screenshots, and highlighted pixel differences.
- **`/eval-factory`** (local only): design and calibrate Harbor tasks to measure how well an agent performs a specific job.
- **`/research-depth`** (local only): push one research idea or experiment loop past the edge of what is known instead of spreading across shallow directions. Unlike `/research`, which delegates primary-source reading to a background agent, `/research-depth` drives deeper investigation and falsification of one claim.
- **`/research-writing`** (local only): turn experiments, a ledger, or notes into a technical research post that states one calibrated finding, its strongest evidence, and where it stops being true.
- **`/research-figures`** (local only): design plots, charts, and diagrams for a research writeup so each visual makes one standalone claim backed by takeaway captions and raw examples.
- **`/theory-of-mind`** (local only): make a handoff, document, or other output usable by someone who will not see the conversation that produced it.
- **`/summarize-pr`** (local only): build a simplified HTML overview of a pull request (direction, shortened diffs, flow charts, decisions, open human review threads, and tests) so a reviewer can check the PR's direction without reading all of its code. Unlike `/pr`, which writes the PR description body itself, `/summarize-pr` produces a standalone review page. Reviewers can mark sections and diffs as read and see what changed since their last pass. In Claude Code on the web it can render charts with Chromium and fetch review threads even when the sandbox blocks GraphQL.
- **`/video-from-e2e`** (local only): turn a Playwright end-to-end test into a 1080p demo video of the real UI in motion, inside laptop and phone frames, with a numbered title per step and who is using the app.
- **`/intention-group`** (local only): organize code reviews, change walkthroughs, PR descriptions, and commit series by independent engineering intent (Problem, Approach, Implementation) rather than alphabetical file order, so reviewers can skim low-risk mechanics, close-read invariants, and revert a rejected group cleanly.

- **`/grill-me`**: the same relentless interview as `/grill-with-docs`, but **stateless**: it saves nothing locally and builds no `GLOSSARY.md`. Reach for it when you are **not working in a working directory** (sharpening a plan, a design, a piece of writing, anything with no repo under it). If you are in a working directory, use `/grill-with-docs` instead: it runs the same interview and leaves a paper trail, so it is strictly the better one.
- **`/grilling`** is the interview primitive itself: rounds, the frontier, facts are the agent's job and decisions are yours. `/grill-me` and `/grill-with-docs` are the two named ways in, and `/triage`, `/wayfinder` and `/improve-codebase-architecture` all run it internally. Reach for it directly only when you want the interview with no wrapper around it.
- **`/prototype`** is a small, throwaway program that answers one design question: does this state model feel right, or what should this UI look like. Throwaway is a constraint on how the code is written, not a promise to destroy it: the answer folds into the real code, and the prototype itself is kept as a **primary source** on a `prototype/<name>` branch out of main, pointed at from the implementation issue. It's the detour in step 2 of the main flow, but reach for it any time a design question is hard to settle on paper.
- **`/research`**: delegate reading legwork to a **background agent**: it investigates a question against **primary sources**, then leaves a cited Markdown file in the repo. Keep working while it reads; check on it, add to it, redirect it, or cancel it mid-run, and it reports back when done. The file it produces is something to take *into* the main flow at `/grill-with-docs`, since research feeds the thinking rather than replacing it.
- **`/to-questionnaire`** comes in when the thing blocking you isn't in your head or the codebase but in **someone else's**, and it writes them a questionnaire to fill in. It's the inverse of `/grill-me`: instead of interviewing you about the subject, it interviews you about the **send** (who it's going to, what you need back) and aims the questions at the gap. What comes back is material for `/grill-with-docs` or `/to-spec`.
- **`/wizard`** is for the steps only a **human** can take: provisioning infrastructure, setting up credentials or CI secrets, clicking through an unfamiliar third-party dashboard, running a one-off migration or cutover. It generates an interactive bash script that opens each URL, captures each value, and writes it into `.env` and GitHub secrets, so the procedure stops being something you re-explain to an agent every time. Model-invoked, so the agent reaches for it the moment it hits a wall only you can pass. If the agent could just do it itself, it should; this is for where a human is genuinely in the loop.
- **`/telegram-message`** (personal, linked locally rather than shipped in the plugin): send whatever the user asks to send to Seefs' Telegram. The request is the only trigger.
- **`/wait-what`** is the corrective for a message that didn't land. Use it mid-conversation, inside any other skill, and the agent re-pitches what it just said with the context you were missing, in plain English, using the `GLOSSARY.md` vocabulary. It works after the fact; `/grill-with-docs` is the upfront cure, because a shared language agreed early is what stops the jargon arriving at all.
- **`/teach`**: learn a concept over multiple sessions, using the current directory as a stateful workspace.
- **`/writing-for-agents`** is the reference for writing documents agents consume: skills, AGENTS.md, pointed-at docs.

- **`/software-factory`** (experimental, installed separately rather than shipped in the plugin): shared language, task examples and service surveys for designing an agent-driven software factory. Invoke it alongside a grilling session when deciding which tasks to automate, which services to use and where human review belongs; it is a design reference, not a factory runner.
- **`/ea`** (experimental, installed separately rather than shipped in the plugin): your executive assistant that keeps your context clear by delegating tasks to fresh background subagents while keeping the conversation in the main session, and recording what it learns in a dated wiki (preferring an existing shared wiki) so the next session picks up the thread. It offers recurring jobs when tasks plainly recur, offers environment or convention fixes after friction, samples sessions for retros and takes larger work through spec, tickets and implementation. Invoke it yourself when you want an ongoing coordinator across tasks rather than a build of one settled spec.

## Precondition

**`/setup-matt-pocock-skills`**: run before your first engineering flow to configure the issue tracker, triage labels, and doc layout the other skills assume. Custom issue trackers also work.
