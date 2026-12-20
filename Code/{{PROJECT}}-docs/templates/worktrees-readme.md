# worktrees/

This folder holds Throughstone's STEP worktrees on this machine. A worktree is a second working
copy of a repo, checked out on a STEP's branch, so STEPs can run side by side without touching
the main checkout. See `Code/{{PROJECT}}-docs/METHOD.md` §7.

- Each STEP has one folder, `step-NNNN/`, with a worktree for each repo the STEP touches. In a
  mono-repo project the folder is itself the STEP's worktree.
- Nothing in this folder is committed: the `.gitignore` beside this file ignores all of it. The
  work inside each worktree is committed to its STEP branch as usual.
- When a STEP closes, its folder is removed, once its work is committed and its branch is merged
  or pushed. Run `git worktree list` in a repo to see every worktree it has.
- Remove a worktree with `git worktree remove`, never by deleting its folder. Deleting the folder
  throws away anything not yet committed, and git keeps the branch marked as in use.
- A tool run from the repo root (a test runner, linter, bundler or file watcher) should skip this
  folder: add `worktrees/` to its ignore list.
