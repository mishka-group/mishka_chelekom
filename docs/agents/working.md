# Working here: clones, tests, who uses this, gaps

## Tests on their own

`mix test`, with no `MIX_ENV` exported. A fresh clone needs `mix deps.get`, and `bun` on the `PATH` for the tests that install
npm packages: no database and no service. The whole suite takes minutes, so run the files you touch. The two apps under
`development/` have deps, tests and a `mix precommit` of their own, run in their own folder.

## Which repo a fix goes to

Put each fix in the repo that owns the behaviour (the table of `AGENTS.md`). Nothing is pushed to `master` directly:
`.claude/hooks/block-dangerous-git.sh` refuses `git push` from an agent's shell: leave the branch
committed and say so, and the owner (or a session the owner allows) pushes it and opens the PR.
When a fix needs another package's new release, that package is released first.

## A change in another repo

You work in repo A, and the task changes repo B: a folder in `__extensions/`, a sibling or a clone. B's own rules hold for everything that
lands in B.

1. **Before the first edit in B**, read B's `AGENTS.md` and the page its table names for the task. The session loaded the rules, hooks
   and skills of the folder it started in, so B's are not in front of you until you open them.
2. **B gets its own branch, commit and PR**, in the shapes of B's `docs/contracts.md`, with B's labels and milestones. The same holds for
   an issue you open in B while you work in A.
3. **B's records are written in B**: its `FRICTION.md`, `TODO.md`, `GLOSSARY.md`, ADRs, `CHANGELOG.md`, usage rules, guide and handoff say what
   changed there. A's records say only what changed in A, with a link to B's PR.
4. **B's gate runs in B**, and each repo's report names its own checks.
5. **Where the two differ, B's rule wins for B's files.** When B is public, nothing private of A goes into its files, issues, commits or PRs.
6. A repo B with no setup keeps its own `CONTRIBUTING` and the style of its code. Offer the setup; add it when the owner says so.

Done when "Landing" of `docs/contracts.md` is gone through once for each repo you changed, and `git status` is clean in each.

## Skills

`.claude/skills/` holds Mishka's skills (code design, CI, release, localize, verify), the Elixir skill and Matt
Pocock's engineering skills (MIT).

What the tree does not say:

- **The components are templates, not modules**: `priv/components/<name>.eex` (styled) and `priv/headless/<name>.eex`, each with a `.exs` that names
  its options, what it needs and its `docs:` facts. `mix mishka.ui.gen.component` writes one into a project as that project's own code.
- `development/web` is a Phoenix app that renders the generated components, and `development/mob` a native app where the mobile ones are made
  ([mob.md](mob.md)). Both read this repo as a path dependency; neither is in the package. Each has its own `CLAUDE.md`, which holds there.
- Files a task writes, never edited by hand: `priv/cms_ui_kits/*.json` (`mix cms.kits`), `priv/mob` (`mix mishka.mob.sync`),
  `documentation/dsls/`, and the components in `development/web/lib` (`development/web/idempotency_check.exs` fails when they are stale).
- `priv/assets/js` holds the hooks and engines, tested with `node --test` in that folder.
- The skill of this repo alone is `mob-component-fix`: the seven things that ship with a fix of a mobile component.

## Who uses it

`docs/STRUCTURE.md` shows who depends on this library. Before you change what others call, search the callers in the sibling
checkouts (`../<name>`) or on GitHub. A caller with a sibling checkout compiles it, one without it takes the Hex release: say which
one you tried.

## Working in parallel

The owner's checkouts are read only. Each agent works in its own clone or worktree. A task is done when everything it made is
committed on its PR branch. A worktree is removed only after its commits are proven to be there
(`git branch --contains <commit>`, `git status` clean, no stash), so no code is lost.

**One branch per repo.** Before a task ends, check every worktree and temporary branch: each commit is on the repo's one PR branch.

## Learn from the existing code

Hard rule 3 in full. Before writing a new piece, find the same shape already built and follow it:

| For | Read |
|---|---|
| a Spark DSL with its formatter entry, cheat sheets and docs | `guarded_struct/lib/guarded_struct/dsl/`, `mishka_gervaz/lib/mishka_gervaz/dsl/` |
| events, hooks, a registry kept on every node | `mishka_installer/lib/event/` |
| a provider behind a contract, stand-ins for it, a test kit shipped in `lib/` | `mishka_pay/lib/mishka_pay/` (`test.ex`, `provider_case.ex`, `__test/`) |
| Igniter tasks and their tests | `lib/mix/tasks/`, `test/mix/tasks/` |
| an optional dependency, compiled only when the project has it | `mishka_slug/lib/mishka_slug/` (`ash.ex`, `change.ex`) |

## Known gaps

A gap is a limit, a missing piece or a TODO written anywhere. The commit that writes one adds its line to `TODO.md`, with the
GitHub issue's link; search the issues first. The PR that fixes it removes the line and updates every place that names it.
