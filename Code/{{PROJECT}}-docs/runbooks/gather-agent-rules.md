# Runbook — Gather Agent Rules

> **When to run:** once when a project first takes `rules.md` and `notes.md` (its upgrade in
> `UPDATING-THROUGHSTONE.md` says so), and at `inv-4` of an adoption, for the agent-instruction
> files the inventory found (`RETCON-PROMPT.md`). Run it again whenever the user finds rules kept
> somewhere else. It is an operational procedure, not a STEP.

Rules for agents end up wherever an agent happened to write them: a tool's memory, an instruction
file, an edit to `AGENTS.md`. There, no check-in sees them, other tools and teammates can't read
them, and they pile up. This runbook moves them into the project's homes and keeps the user in
charge of every move: nothing is moved, rewritten or removed without the user's yes.

1. **Ask where the agents' rules live today.** If the user isn't sure, name the likely spots for
   the tools they use: the tool's memory folder, a user-level instruction file, the root
   `CLAUDE.md` / `AGENTS.md`, `.cursor/rules` and the like. Compare this project's `AGENTS.md`,
   `METHOD.md` and `prompts/README.md` with the Throughstone release they came from, to find
   rules the project added. Ask permission before reading each place, especially anything
   outside the workspace.
2. **Read every entry and list each with a proposed sort.** Read each one; don't sort by
   searching for status words such as CLOSED, which are unreliable.
   - **Project rule** → `rules.md`. **Personal rule** → the rules section of root
     `.throughstone/local-user.md`. A rule is something the user said or approved; a lesson an
     agent drew for itself is an agent note, even when it reads like a rule.
   - **Work and notes to keep** → `notes.md`: open work, supporting material, or a scratch idea
     the user wants kept.
   - **Agent note** → stays where it is, out of both rule files. One written into `AGENTS.md`,
     `METHOD.md` or `prompts/README.md` does not stay: an upgrade replaces those files. Offer to
     move it to `notes.md` or drop it, and remove a heading the move leaves empty.
   - **Stale** → drop, but first take out any line that still applies and sort it on its own.

   Merge duplicates by topic, check whether the target file already holds the rule, and flag
   expired windows.
3. **The user confirms the sort group by group,** and can move any single entry. Show each rule
   in the wording it will have: what it covers, what it doesn't, and why.
4. **Write what the user confirmed.** A rule keeps its date and whose message it was where its
   entry gives them. Where it doesn't, the rule gets today's date and "confirmed at upgrade" or
   "confirmed at adoption" as its source: don't make up an original date. It holds "until changed"
   unless the user names an end. Add the work and notes to keep to `notes.md`, dated the same way.
5. **Offer to remove the moved entries from where they came from.** Do it only on a yes: a tool's
   memory and an adopted repo's own files are not this project's to clean up unasked.
