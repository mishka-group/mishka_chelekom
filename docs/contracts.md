# Contracts: fixed output shapes

Any agent working here reports in these shapes. "The author" writes; "a separate reviewer" checks.

## Landing (when a piece of work is done)

Go through the list before you land. Each line is done, or named in the handoff as not needed, with why.

- [ ] **The skill was followed**: `mishka-code-design` and its reference for what you touched, then the hard rules. Where
  they disagreed, the row is in `FRICTION.md`.
- [ ] **Shapes are guarded_struct**, each on its line of "Decide where a shape belongs" in
  `docs/agents/guarded-struct.md`: one nested shape, no small struct modules beside it, no new plain map.
- [ ] **The area's guide** in `docs/agents/` says what is true now. A new area has its guide.
- [ ] **The usage rules** (`usage-rules/`) name each new component, option, task or public function, with
  its example, and say "now" where one that was "not yet" runs.
- [ ] **`GLOSSARY.md`** has each new word, and only one word for each thing.
- [ ] **An ADR** (from [adr/adr-template.md](adr/adr-template.md)) for a decision that is hard to reverse, surprising and had another option, with its line in
  `docs/adr/README.md`.
- [ ] **`FRICTION.md`** has each guess, and what catches it.
- [ ] **`TODO.md`** has each gap, and lost the lines you closed.
- [ ] **`CHANGELOG.md`** has the change a user sees.
- [ ] **`docs/INDEX.md`** has each new page and the handoff, under its area.
- [ ] **Shared files for agents** are in the setup repo too, as a PR: "A shared file changed", below.
- [ ] **The handoff**, below.
- [ ] **The gate** is green on the last commit, that of the app under `development/` too when you touched it.

## A shared file changed

[my-ai-project-setup](https://github.com/shahryarjb/my-ai-project-setup) is the source of truth for the files for agents in all our projects. What
changes only here makes the projects drift apart.

- **Shared**: what would be just as true in another of our projects. A skill, a hook, a Credo check, a page of `docs/principles/`,
  the general part of a guide or of `AGENTS.md`.
- **Only ours, so it stays here**: the rows of `FRICTION.md` and `TODO.md`, the glossary, ADRs, handoffs, and each line about
  Mishka Chelekom itself.

1. In a clone of the setup repo: a branch from the newest `master`, and the change under `project/`, or `optional/` when not every
   project needs it. The names of this project become the placeholders its README lists.
2. **That repo is public**: no private name, path, code or key goes there.
3. A new file gets its line in `bin/files.tsv`, and its source in `SOURCES.md`. `bin/nothing-lost` shows no sentence without a place, and
   `reuse lint` passes.
4. Open the PR and link it in the PR here. The owner merges it. The other projects take it from there with `bin/check`, each in
   its own PR.

A shared file that is better in the setup repo than here is brought here the same way, never fixed a second time by hand.

## Task report (the message that ends a task)

- A title line with ✅ and 3 or 4 lines: what it is, why, where (commit or PR).
- A tree of what changed: added ✚, changed ✎, removed ✖, one short comment each.
- A checks table: each check and its result.
- Decided: choices made without asking, with the reason.
- Your to-do: only what blocks, or a fact only the owner has.
- A stage table (✅ 🔄 ⏳ ❓ ⏸️) only in the message that ends a task.

## Before you start

- The plan is the issues of this repo: read the open ones before starting. Research goes on the issue as a comment. Every issue and PR carries its labels,
  its version's milestone and what blocks it.
- An issue in a public repo names nothing private.

## Commit

`type(scope): what the code now does`, related files only, staged by path. No step numbers, tool
names or "findings". Never amend, force-push or rebase what is pushed. Branches are pushed, `master` changes only through a PR, and
nobody force-pushes. The git hook refuses
every push an agent makes: hand a refused command to the owner, never try another spelling.

## Nothing private, and the licence

- **Private stays private**: this repo is public, and so is every file, issue and commit in it. A sibling extension in `__extensions/` that is not public on GitHub (check
  with `gh repo view`) is private: take its patterns, never its names, code, text, data or details, into this repo, its
  issues or commits. Mishka Automation is the exception: it is public, so its names, files and patterns may be cited
  here. In code it is still only an optional dependency.
<!-- REUSE-IgnoreStart -->
- **Apache-2.0 and REUSE**: every new source file starts with the SPDX header that
  `test/mishka_chelekom/agent_files_test.exs` has (the older files, `mix.exs` too, have none yet: `TODO.md`); a file that cannot carry one is
  listed in `REUSE.toml`. `reuse lint` names those older files and
  must name no new one. Every change a
  user sees gets a line in `CHANGELOG.md`.
<!-- REUSE-IgnoreEnd -->

## Pull request

One open PR per repo; each task is a commit in it. Title in commit style. Body:

1. `## 👀 At a glance`: a Mermaid diagram (before and after, or the flow) with emojis.
2. One row per problem: Before / Now / Test it (the fastest check and the expected result).
3. Where it helps, the change shown small: a diff sketch or a tree with one line each.
4. One checks line, then `Fixes #N` or `Part of #N`.

Only the owner merges.

## Labels, milestones and what blocks what (every issue and every PR)

GitHub is the plan's history, so every issue and PR carries it, set when it is opened, not later:

- **Labels**: only the repository's existing labels (`gh label list`); never invent one. The kind
  (`Kind:Enhancement`, `Kind:Bug`, `Kind:Documentation`, `Kind:Question` and their like), and `Note:Wontfix`; the other
  triage states have no label yet (`docs/agents/triage-labels.md`).
  A missing label is asked for, not created.
- **Milestone**: the version it ships in, from the existing milestones
  (`gh api "repos/<owner>/<repo>/milestones?state=all"`). A new
  version's milestone is created only when the owner names that version. A PR takes the milestone
  of the issue it closes.
- **What blocks what**: when an issue cannot start before another, it is written in the body
  (`Blocked by #N`) **and** set on GitHub as a dependency, so both views agree:

      id=$(gh api repos/<owner>/<repo>/issues/<blocker> --jq .id)
      gh api repos/<owner>/<repo>/issues/<blocked>/dependencies/blocked_by -F issue_id=$id

  A step of a larger issue is a sub-issue of it on GitHub
  (`gh api repos/<owner>/<repo>/issues/<parent>/sub_issues -F sub_issue_id=<child id>`), besides
  `Part of #N` in the body.
- **History**: one commit per task, `type(scope): what the code now does`; a PR's body names its
  issue (`Fixes #N` / `Part of #N`); a merged PR leaves its milestone and labels in place; a changed
  decision is written on the issue as a dated comment, never by rewriting the old text.
- When `gh pr edit` fails (Projects classic), set a PR's milestone and labels through
  REST: `gh api -X PATCH repos/<owner>/<repo>/issues/<pr> -F milestone=<number> -f "labels[]=<name>"`.

## Issue

Title `<Area>: <what a person can do when it is done>`. Body: `Part of #N`, the goal in one or two
lines, steps as checkboxes, and `Done when` checkboxes (each a test, a log line or a picture). A
library bug: example code in a fenced block, the workaround used today, one `Done when` line.

## Handoff

There is no root handoff file: the newest file in `docs/handoffs/` is the handoff. Before it is written: the list of "Landing" is done, CI green on the last pushed
commit, the branch not behind `master`, and every clone clean and pushed.

`docs/handoffs/YYYY-MM-DD-<task-slug>.md`, written with the `writing-for-agents` skill:

- Done: commits and PRs.
- Checks: each one with its result.
- Files for agents: the lines of "Landing", each "updated" or "not needed" with why: skill, shapes, guide, usage rules,
  glossary, ADR, friction, todo, index.
- Guessed: links to the `FRICTION.md` rows.
- Next.
- Questions for the owner.
