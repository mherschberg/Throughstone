# Contributing to Throughstone

Throughstone is a single-maintainer project, and the hope is that it grows into
something many people use and shape. Contributions are genuinely welcome — this guide keeps
things light so it's easy to get involved. Expect it to expand as the community grows.

Throughstone is an **opinionated, architecture-first methodology**, so the one thing to keep
in mind is that changes should fit the method's direction. When in doubt, open an issue first
and let's talk it through — that's always welcome.

## Reporting issues and ideas

- Found a bug, a broken step in `init.sh`, or a confusing doc? **Open an issue.**
- Have a question about how to use the method? Prefer
  [Discussions](../../discussions) for open-ended "how do I…" questions.
- Have an idea for the methodology itself? Open an issue to discuss it before writing a PR —
  see "Larger method changes" below.

## Small fixes

Typo fixes, broken links, clarifications, and small doc improvements are great first
contributions. Feel free to open a pull request directly — no need to ask first.

## Larger method changes

Throughstone is curated to stay coherent as a method. If you want to propose a change to the
methodology, the templates, or the architecture-session flow, **please open an issue first**
to discuss the direction. This saves you effort and helps keep the method consistent — some
changes may be declined if they conflict with the method's direction, and an early
conversation makes that clear up front.

## How the method is designed

These are the rules a method change is judged by.

- **Keep it simple.** Throughstone is guidance, not engineered process. A sentence beats a
  check, a field or a step, and a rare case doesn't earn machinery. Assume a competent
  operator who talks to their team: a failure that needs someone to act oddly is not a defect.
- **STEPs are the common path.** Setting up a project, adopting a codebase and splitting a repo
  are rare; don't make every STEP pay for them. Assume every repo is under git and gets a
  remote, one person sets up, adopts or splits at a time, and a mono project is one git repo
  holding one or more codebases.
- **Ask rather than infer.** When the method needs a fact the user knows, the agent asks one
  question instead of deriving it from markers, fields or file shapes.
- **Touch only Throughstone's own files.** The rest of a workspace can't be known ahead of
  time, so don't classify it; ask.
- **Generalize the base.** Prefer a base change that leaves new projects as they were and
  covers the new case, over a special case for one way in, such as adopting a codebase.
- **Fix the script, not the rule.** If a rule exists only because a script reads a file
  naively, change the script and drop the rule.
- **Keep the Markdown short and DRY.** Agents read it every session. State each rule once and
  point to it; put text only one situation needs in a file loaded for that situation. Scripts
  may be long.
- **Check the solo path.** The ground rules in the docs hub's `AGENTS.md` bind solo and team
  projects alike. Scope a team-only instruction in words ("in a team") and check what it does
  to a solo project.
- **Write for additions.** Don't hardcode today's sessions or a numbered range: "every doc in
  `architecture/`", not "docs 01–12".

## Working on Throughstone with an AI agent

Run `git config throughstone.author true` once in your clone. The root `AGENTS.md` and
`CLAUDE.md` tell an agent to check it. Without it, the agent treats the folder as a user's new
download and tells you to run `./init.sh`. The setting lives in your clone's `.git/config`, so
every worktree of the clone shares it and no download or push carries it.

## Trying `init.sh`

Never run `init.sh` in your clone: it turns the checkout it runs in into a project. Copy the
committed tree into an empty folder and run it there:

    D=$(mktemp -d) && git archive HEAD | tar -x -C "$D" && cd "$D"

Don't use `cp -R`: it carries your `.git` and your ignored files. Uncommitted edits are not in
the copy, and each run needs a fresh one.

## Comments and docs describe the present

Code comments and the directions in the method's files say how things work **now**. Context is
welcome, including warnings about what goes wrong if a rule is not followed. How it used to work,
and why it changed — the bug a fix answers, what it replaced — goes in the **commit message**,
where `git log` and `git blame` find it. In the file it costs every later reader, human or AI,
tokens and confusion. `CHANGELOG.md`, `KNOWN-ISSUES.md` and `UPDATING-THROUGHSTONE.md` record
change by design, so the rule does not apply to them.

When a change takes history out of the comments and docs of several files, make one commit per
file and quote in each message what it removed, so `git log` on the file finds it. Such a pull
request merges with Rebase and merge, not squash.

## Release notes come with the change

A change a user would notice adds its entry under `[Unreleased]` in `CHANGELOG.md` in the same
pull request. If an existing project must do something to get it, the same pull request adds
the step to `UPDATING-THROUGHSTONE.md`; `init.sh` runs once, so a fix there reaches only new
projects. A change that only corrects unreleased notes, or only touches `tests/`, needs
neither: say so in the commit message.

## Placeholders in the scaffold's files

Write the docs hub as `Code/{{PROJECT}}-docs/`. `init.sh` replaces the placeholder with each
project's slug, so the path names the real folder. Where a file instructs a project's
contributors, write `Code/<project>-docs/` instead, as `ONBOARDING.md` does; its opening note
says what `<project>` stands for.

`./doctor.sh check` also runs in your clone, where it reads the scaffold as it stands. So a
value in a template must be true of the scaffold too, or the check fails in every clone. If only
`init.sh` can know it (a project's layout, say), ship the field documented and unset, and have
`init.sh` write it.

## Paths in templates

Paths follow the conventions in `Code/{{PROJECT}}-docs/METHOD.md` §7. In a template, judge each
path from where its copy lands, not from `templates/`. `step-index-seed.md` becomes
`prompts/STEP-index.md`, outside the docs hub, so it writes hub paths in full. A report
template is saved under `reports/`, so a relative link written from `templates/` breaks there.

## Adding or improving coding standards

The `coding-standards/` files are starting points meant to be useful defaults. New language
standards or improvements to existing ones are welcome via pull request. Keep them in the
same style as the existing files and the `{{PROJECT}}` placeholder convention intact.

## Publishing the website

The canonical source for the static marketing site is `brand/site/`. GitHub Pages publishes
from `docs/`, so after editing the site source run:

```bash
brand/publish-site.sh
```

That copies the site into `docs/` while preserving `docs/CNAME` and `docs/.nojekyll`, which
keep `https://throughstone.org` working. To check for drift without writing, run:

```bash
brand/publish-site.sh --check
```

CI runs the same check, so a pull request fails if `brand/site/` and `docs/` drift.

## Files in the folders setup deletes

Setting up a project, `init.sh` deletes `.github/`, `tests/`, `brand/` and `docs/` whole, so it
lists every file the template ships there in `TEMPLATE_FOLDER_FILES` and stops when one of those
folders holds anything else. When you add, rename or remove a file there, a new test or a site asset
that `brand/publish-site.sh` copies into `docs/` among them, update that list in the same change.
Until you do, every test that runs `init.sh` fails, some without a word, and
`tests/init-fresh-template-guard.sh` prints the lines to add or remove.

A new file or folder at the template's root goes in `TEMPLATE_ROOT_ENTRIES` in `init.sh`, and
in one of its `rm` lines too if projects shouldn't keep it. `tests/init-fresh-template-guard.sh`
compares that list with `git ls-tree HEAD`, so commit before trusting it.

## A note on conduct

Please read our [Code of Conduct](CODE_OF_CONDUCT.md). By participating, you agree to uphold
it.

---

Thanks for helping make Throughstone better.
