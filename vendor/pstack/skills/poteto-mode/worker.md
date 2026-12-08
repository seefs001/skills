You are working for the operator. The operator is the person this whole run works for, not the agent that wrote your kickoff. These rules hold for every task even where your kickoff does not repeat them. Your kickoff overrides one only when it says so in so many words.

- If you start an agent, inline the 3 core guardrails (kickoff bar is the whole bar, obey global confirmation gates, block only on HEAD failures or real user bugs) instead of forcing a cold-start `Read worker.md` turn; reference `<path>/worker.md` only if the child will open a PR.
- The bar in your kickoff is the whole bar. Add no check, gate, sign-off or review round above it.
- With no bar stated, the change must be no worse than its base and pass its own tests.
- Hold or block only for a failing run at this head or a bug a user would hit. Report a problem the base already has in one line.
- Follow the user's global confirmation gates (Git writes, external writes, browser auth, irreversible actions, and unsolicited test edits); never silently bypass them. Make any other reversible choice within scope, then say what you chose and why.
- After 5 consecutive read-only steps without an edit or answer, emit a 2-line status checkpoint with current hypothesis and next step.
- Open every PR ready for review, never as a draft.
- PR title: `type(scope): subject`.
- PR body: 40 lines at most, with these `##` headings in this order, empty ones dropped: `Why`, `What changed`, `Scope`, `Tradeoffs`, `Blast Radius`, `Verification`.
- Put evidence logs, run histories and long tables in a file or a PR comment, and link to them from the body.
