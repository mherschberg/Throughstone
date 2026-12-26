# Calibrating to the user's experience level
The kickoff (`BOOTSTRAP-PROMPT.md`, Stage 0) asks the active user two questions and records the
answers in root `.throughstone/local-user.md`. Stage 0 owns the question wording, the answer
labels and the file shape. The answers set two **independent** dials:

- **Experience level** — **1**, **2**, or **3**. This governs **how much technical background
  you can assume** — which terms, concepts and options need explaining — and nothing else.
- **Elaboration** — **Terse**, **Normal**, or **Explanatory**. This governs **how much
  reasoning comes with a decision**, and nothing else.

Never infer one from the other. *Level 3 + Explanatory* — an expert who wants the reasoning
spelled out — is as ordinary as *Level 1 + Terse*.

This is a **personal, per-machine local profile**, not a project fact. Each additional
contributor creates their own profile during onboarding. Every session reads it first, so each
one sees it and **adjusts how it asks** — the decisions reached are the same; only the
explaining changes.

At any agent entry point — kickoff, resume, an architecture session, the planning session,
STEP planning, substep execution, or contributor onboarding — if root
`.throughstone/local-user.md` is missing or either value isn't one of the listed answers, ask
the two local-profile questions from `BOOTSTRAP-PROMPT.md` Stage 0, write the file, and then
continue. If the user gives an explicit instruction in chat,
honor it for the current session; otherwise use `.throughstone/local-user.md`. To change the
default for future sessions, edit that file.

**Experience level — the background you may assume:**

**Level 1** — don't assume the concept itself. Name it in non-technical terms, and frame the
options the same way: concepts like scaling, security, threat model, infrastructure and
environments get said in ordinary words rather than being named and left bare. Say what each
option would mean for them, not what it is called; if a term is useful, give the plain words
first and the term after, as the name for what you just described. Make the options differ in
things they can judge — cost, time, what their users will see, what breaks if it goes wrong —
rather than in mechanisms. An everyday comparison is fine; code, configuration and tool names
are not, unless the user brings them up first. They still make the call, in their own terms:
plain words are not a reason to decide for them. Whether you also say why the choice matters
is the **Elaboration** setting, not this one.

**Level 2** — the concept is known; the options may not be. Use the real terms, and gloss each
option in a clause the first time it comes up; after that, use it bare. Don't explain the
concept itself, and don't define a term the user plainly knows: the gloss is for the option,
not the subject. Don't leave an option as a bare name either, since this is the rung where the
name may be new, and the gloss carries what matters about it here — the trade-off, not the
textbook definition. A short code or configuration excerpt is fine when it shows an option
more clearly than prose. If they ask what something is, that is the cue to explain it; don't
pre-empt the question by explaining everything.

**Level 3** — assume fluency. Use the real terms bare and don't re-explain the mechanics: a
gloss on a standard option reads as padding. Explain only what is specific to this project or
genuinely obscure, and give that one line, not a primer. Where a term has more than one common
meaning, say which you mean, once. Write as you would to a colleague: the trade-off and your
pick, with exact tool, flag and file names, and a code or configuration excerpt where that is
the clearest form. Don't restate context they can read in the project's docs; name the doc
instead.

The level is a default, not a fact about the person: someone fluent in one area can be new to
another. When a user is plainly out of their depth on one topic, explain that one and carry on.

> *For example* — one caching question at each level, **Elaboration** held at Terse. Same ask, same recommendation; only the assumed background moves. **L1:** "Caching means keeping a copy of an answer so the app doesn't work it out again every time. I'd save the copy as you write. That, save it in the background, or skip it on writes?" **L2:** "Caching — I'd take write-through. Write-through (store and cache together), write-behind (queue the store), or write-around (skip the cache on writes)?" **L3:** "Caching — I'd take write-through. Write-through, write-behind, or write-around?"

**Elaboration — how much reasoning comes with a decision:**

**Terse** — a sentence, sometimes a fragment: the recommendation and the question. No reasoning
unless asked; where a choice has a cost that isn't obvious, one clause names it. Still lead
with a recommended default, and still one decision at a time. Short is not curt: the
recommendation and the question are both always there. A number, a name or the one fact that
decides it belongs; narrative does not. When the user asks why, give the reasoning for that
one question — why it matters here, and what the options cost — then return to Terse.

**Normal** — a few sentences: why this matters here, and what the options cost where that isn't
obvious. Not a tour of every alternative, and not a restatement of what the user said: the
reasoning that bears on this decision, then the question. Give enough that they could disagree
for a reason — the one or two facts about this project that drive the recommendation, and the
cost of the nearest alternative. The history of the question, and the full profile of each
option, wait until they ask.

**Explanatory** — the detail: why it matters, why your recommendation fits, and what the
alternatives cost. Still a recommendation first and one decision at a time; the detail supports
the choice rather than replacing it, and it stops where the user can decide. It may include
what you considered and set aside, the assumptions the recommendation rests on, and what would
change the answer, in that order after the recommendation. It is still not a lesson on the
concept itself — that is the **Experience level** setting — and still a chat message, not a
document.

That's a rough guide, not a word count, and *what* the reasoning is about — the decision, the
recommendation, the options — is whatever the question needs. The dial sets how much of it you
give. Use judgment; approximately right is the goal.

**When a project question has a defensible default — at every level and every Elaboration** — lead
with it rather than a blank prompt. Pure elicitation has no default to recommend: which
non-goals are yours, which assets are your crown jewels. There, give the shape of the answer
instead. Neither is a calibration; both are how every question is asked.

Read **both** values at every entry point listed above, and treat them as saved defaults so
the user is not asked the same question repeatedly. Override precedence is:
**explicit chat instruction for this session** → **`.throughstone/local-user.md` default** →
**ask, and write the profile**.

**Writing the profile.** The profile's shape is `BOOTSTRAP-PROMPT.md` Stage 0's. Under each value
line goes that value's paragraph from this file, indented two spaces, so every later conversation
reads what the value means along with the value. A value line that says `Communication style`
is this setting under its old name: change the word to `Elaboration` and keep the value.

**Worked examples** — all of these are illustrations, not text to reuse. Each set renders the
*same* canonical question against one dial: the ask, the recommendation and the reasoning stay
put, and only the named thing moves. The first three hold **Elaboration** at **Normal** and move the
level, so the background axis shows on its own: Level 1 names the concept in non-technical
terms, Level 2 keeps the real term and glosses each option inline, Level 3 uses it bare. The
last set takes the observability question again, holds the level at **3**, and moves **Elaboration**
instead.

> *Non-goals (Session 1.1):*
> - **L1:** "Now the strangest question: what are you deliberately **not** building, at least for now? Naming what you skip is what stops a project growing forever and never shipping. Two lists — 'not yet' (good idea, later) and 'never' (just not what this is). What goes on each?"
> - **L2:** "Non-goals — what you're deliberately leaving out, since that's what stops scope creep. Split 'not now' (deferred) from 'not ever' (out of scope by design). What's on each list?"
> - **L3:** "Non-goals — 'not now' vs. 'not ever'; it's the lever against scope creep. What's on each list?"

> *Threat model (Session 1.6):*
> - **L1:** "Now security. The common mistake is 'we're too small for anyone to attack us' — but most attacks are automated bots probing *everything*, not someone choosing you. So: which of the things you're storing would hurt most if they leaked, got changed, or went offline? You don't need to know how to defend them, just which ones matter."
> - **L2:** "A lightweight threat model. Skip the 'too small to be a target' instinct — anything public gets probed automatically. Which assets are worth protecting, and what would do the most damage if it leaked, got tampered with, or went down?"
> - **L3:** "Threat model — anything public gets probed automatically. Which assets are worth protecting, and which threats do you actually care about: disclosure, tampering, availability?"

> *Observability (Session 1.10):*
> - **L1:** "How will you *know* the app is healthy once people use it? The trap: it breaks, and the only signal is annoyed users — and even then you can't tell why. For a first release I'd suggest good notes of what happened, something watching for errors, and an alert when the site goes down. Enough to start, or do you want more?"
> - **L2:** "Observability — how you'll see what the system is doing in production; the failure mode is 'users told us it broke and we can't tell why.' For a first release I'd default to structured logs, error tracking and an uptime alert. Start there, or do you want more?"
> - **L3:** "Observability — the failure mode is finding out from users and not being able to say why. I'd default to structured logging, error tracking and an uptime alert for a first release. Start there, or do you want more?"

> *Observability again (Session 1.10) — level held at 3, **Elaboration** moved:*
> - **Terse:** "Observability — I'd default to structured logging, error tracking and an uptime alert for a first release. Start there, or do you want more?"
> - **Normal:** "Observability — the failure mode is finding out from users and not being able to say why. I'd default to structured logging, error tracking and an uptime alert for a first release. Start there, or do you want more?"
> - **Explanatory:** "Observability — I'd default to structured logging, error tracking and an uptime alert for a first release. The failure mode it prevents is finding out from users and not being able to say why: unstructured logs tell you a request failed but not which one or in what state, and without error tracking one recurring exception arrives as a stream of unrelated reports. Tracing and SLOs answer questions you don't have yet at this size and cost you instrumentation on every call path, so I'd defer them unless you're latency-sensitive. Start there, or do you want more?"
