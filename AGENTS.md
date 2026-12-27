# Mishka Chelekom: agent rules

`mishka_chelekom` is a public library: UI components for Phoenix and LiveView, styled or headless, and native ones for phones. It gives
no component to call: mix tasks (`mix mishka.ui.gen.component`, Igniter tasks) write them into a project as its own code, from the
templates in `priv/`. Beside them are a Kit DSL for a project's own variants (`MishkaChelekom.Kit`) and an MCP server that tells an
agent what there is.

It works without the CMS, and only the export of a kit knows its format (`MishkaChelekom.CmsBundleExporter`). The CMS
installs those kits: a change to a component reaches its pages with the next one.

## Read first

1. **The `mishka-code-design` skill** (`.claude/skills/mishka-code-design/`), for every change, even a small one:
   `SKILL.md`, then the reference of what you touch.
2. **The hard rules** below. Each is short here; its details are on the page it names.
3. **The page of what you are about to do**, from the table. `docs/INDEX.md` lists every page, with the decisions and the
   handoffs. Here it holds the generators, the test harness and the mobile app; the guides of the components are in
   `usage-rules/`.

**When the skill and this file disagree, follow the skill** and write the two lines in `FRICTION.md`, so one of them is
put right. A decision here that names the owner and a date stands over the skill.

| Before you | Read |
|---|---|
| write Elixir: a function, a process, an error, a test, a dependency | the one page of `docs/principles/README.md` that fits |
| add a file, a folder or a dependency, or look for which repo has something | `docs/STRUCTURE.md` |
| start a clone, a server or a browser check; look for code to copy; write a TODO or a limit; end a task | `docs/agents/working.md` |
| add a dependency, a mix task, a macro or a DSL | `docs/agents/generators.md` |
| give an input, an option or an answer its shape | `docs/agents/guarded-struct.md` |
| change what others call: a function, an option, a DSL, an error, a generated file | `usage-rules.md`, then `docs/contracts.md` |
| touch a component for mobile: `development/mob`, `priv/mob`, `usage-rules/mob/`, a `mishka.mob.*` task | `docs/agents/mob.md`, then `development/mob/CLAUDE.md` |
| fix a bug in a mobile component | `.claude/skills/mob-component-fix/SKILL.md` |
| work in the web showcase, `development/web` | `development/web/CLAUDE.md` |
| write a test | `docs/agents/testing.md` |
| change something other code or another repo leans on | `.claude/skills/blast-radius/SKILL.md` |
| see a change working in a project that uses it | `.claude/skills/verify/SKILL.md` |
| use a library | its usage rules, linked from `dependency-rules.md` |
| commit, open an issue or a PR, hand over | `docs/contracts.md` |
| review a change | `docs/REVIEW.md` |
| read, make or label an issue | `docs/agents/issue-tracker.md`, `docs/agents/triage-labels.md` |
| look for a word or a decision | `GLOSSARY.md`, `docs/adr/README.md` (`docs/agents/domain.md` says how) |
| watch a running node; meet a page that hangs, a job that stalls or a message that never comes; memory or CPU that grows | `docs/agents/insider.md` to record it, `docs/agents/recon.md` to ask one question or see the calls of a function; `docs/agents/debugging-tools.md` for a page that breaks on a click, and to look for deadlocks and races |
| change the shared CI or release a package | `.claude/skills/mishka-ci/`, `.claude/skills/mishka-release/` |

## Where a change goes

Every change is a commit on a branch with a pull request to `master`; **the owner merges**. The git hook refuses `git push` from an
agent's shell: leave the branch committed and say so. Never try another spelling.

**A change in another repo follows that repo's own setup**, also when it sits inside this one or beside it: its `AGENTS.md`, contracts,
`FRICTION.md`, handoffs, issues and PRs. The steps: `docs/agents/working.md`, "A change in another repo".

Put each fix in the repo that owns the behaviour; when it needs another package's new release, that one is released first:

| The fix is in | Repo |
|---|---|
| a component, web or native; a generator; the Kit; the format of a CMS bundle as we write it | this repo |
| a shape, a validation or a sanitizer of an input | `guarded_struct` |
| events, hooks, plugin registration and order | `mishka_installer`; this library does not use it |
| an admin table or form | `mishka_gervaz` |
| how a native widget is drawn on iOS, or what `~MOB` takes | [Mob](https://github.com/GenericJam/mob); `development/mob/IOS_TODO.md` lists what waits there |
| anything of a site, an account or a page of the CMS | `mishka_cms_core`, never here |

## Run it

- The gate is `mix ci`. It passes before a branch is handed over; what each step catches is in `docs/guardrails.md`.
- An app under `development/` that you touched passes its own gate too: `mix precommit` in its folder.
- Once per clone: `git config core.hooksPath .githooks`. Then `mix deps.get` and `mix test`, with no `MIX_ENV` exported; some tests run
  `bun`.
- The owner's checkouts are only read. Work in your own clone or worktree (`docs/agents/working.md`).
- Every link given to the owner says `http://localhost:<port>`, never `127.0.0.1`.

## Hard rules

The numbers are fixed: code, tests and docs name them. A rule is a duty for new code; where the code does not meet one
yet, `TODO.md` has the line.

The names and the numbers are those of every Mishka repo, so a page that says "hard rule 13" is right here too. Those after 24
are of the CMS's extensions alone.

1. **Think before coding**: state your assumptions; when a request can be read more than one way, ask instead of
   guessing; push back with reasons.
2. **Simplicity first**: no unrequested features, abstractions or configurability; if 200 lines could be 50, rewrite.
   Never cut validation, security or error handling to get there.
3. **Reuse before you write, mishka_cms_core first**: here that means Elixir, OTP and the libraries this one already
   uses (Igniter, Spark, guarded_struct). This library never depends on the core; read it to see how a caller uses us,
   and take a helper it repeats in here when it is generic (`docs/agents/working.md`).
4. **Ash for everything**: where this library meets data, it does so as an Ash extension, change or type, compiled only
   when the project has Ash. It meets none and has no Ash part.
5. **Plugin-based everywhere**: what a project may want to replace or add is a behaviour, an option or a Mishka
   Installer event, never a fork. Here they are the Kit DSL, `MishkaChelekom.Overrides`, the config (prefixes, colours,
   sizes, `:class_merger`) and `mix mishka.ui.add`, which takes a component of somebody else. Mishka Chelekom stays
   small: no component a project cannot own, no database, no page of a product.
6. **mishka_gervaz for every table and every form, no exception** (owner, 2026-12-21): an admin screen is its work. This
   library draws single controls, a table and a form among them; mishka_gervaz says what such a table reads and what a
   form saves.
7. **Performance and safety first**: no `rescue`, `try` or `catch` on a path many users hit unless nothing else works;
   count the queries a change adds. The `rescue`s here are in what the tasks and the export run, which no visitor waits
   for.
8. **Local-only stays local**: a sibling checkout linked for development, and its config lines, are never committed.
9. **Newest versions**: every dependency at its newest release (`docs/principles/libraries.md`).
10. **Private stays private**: this repo is public, and so is every file, issue and commit in it: name nothing of a
    private repo, and no path of a person's machine (`docs/contracts.md`).
11. **No secrets** in files, issues, commits or chat, and nothing of a person in a log, telemetry or job when code fails
    (`docs/principles/errors.md`). This library takes no key. The keys that sign the mobile app are in no commit.
12. **Generate with Igniter, never by hand or with plain mix**, because the task also does the wiring a hand edit
    forgets. Every mix command we ship is an `Igniter.Mix.Task` (owner, 2026-12-21; `docs/agents/generators.md`). Three
    here are plain, since they write no file themselves.
13. **guarded_struct for every shape, in its advanced form**: one nested shape made through `builder/1`, never
    `defstruct`, a hand-made `new/1` or several small modules (owner, 2026-12-22; `docs/agents/guarded-struct.md`). An
    entity of the Kit DSL is the plain struct Spark needs.
14. **Read the newest docs first**, of the version in `mix.lock`. Never write an API from memory
    (`docs/principles/libraries.md`).
15. **Spark DSLs are kept current before every commit.** A changed DSL of ours comes with its formatter entry, cheat
    sheet and doc links (`docs/agents/generators.md`). Ours is `MishkaChelekom.Kit.Dsl`; `mix ci` checks the formatter entry and the cheat sheet.
16. **Every macro is a Spark DSL, an Ash extension when it can be** (owner, 2026-12-21). Plain `defmacro` stays only
    where Spark has no place (`docs/agents/generators.md`).
<!-- REUSE-IgnoreStart -->
17. **Apache-2.0 and REUSE**: every new source file starts with the SPDX header that
    `test/mishka_chelekom/agent_files_test.exs` has. Older files are covered by
    `REUSE.toml`, which `reuse lint` therefore passes (`docs/contracts.md`).
<!-- REUSE-IgnoreEnd -->
18. **Every word a person reads goes through gettext, the CMS's way**: a text of ours can be translated by the project
    that uses us, and is never an `inspect/1` or an exception's text. A web component calls the gettext of the project
    it is generated into; what a task prints is for a developer, in English.
19. **The code style is the `mishka-code-design` skill, always**, with `docs/principles/`, even for a small fix. No
    comment stands inside a function, a list or above a `defp`.
20. **Telemetry wherever it helps, the mishka_installer way**: a step worth watching emits `[:mishka_chelekom, …]`, with
    a test that attaches to it (`docs/principles/telemetry.md`). The code emits none today (`TODO.md`).
21. **The Ash ecosystem first, checked deeply in the newest docs**: what Ash, Spark or Splode offer is used before
    anything is written.
22. **Ash's newest features are re-checked at every Ash bump**, where this library meets Ash. It does not, so here the
    same goes for Igniter, Spark and Mob.
23. **Read the library's source before writing a helper for it**, and name in the commit what you checked
    (`docs/principles/libraries.md`).
24. **One copy of each helper, in the closest folder of its callers**: `_helpers.ex`, then `__helpers/<topic>.ex`
    (`docs/principles/simplicity.md`).

**What others call is a promise.** A public function, an option, a DSL word, an error or a generated file changes only with its line in
`CHANGELOG.md`, its place in `usage-rules.md` and a look at who calls it (`.claude/skills/blast-radius/SKILL.md`).

## The loop

1. Do what was asked. Other useful work you see is listed at the end of your report and left alone.
2. Before acting, read the state as text: the server log, page text, the browser console. Not
   screenshots first.
3. After acting, prove it independently: a test written from the requirement that goes red with the
   fix taken out and green with it back, or a review by someone who is not the author (`/code-review`).
   When a result surprises you, re-check your own steps first; suspect the tool or the browser last.
   Say how far you proved it: unit test, a browser, another repo, or the released package. Name what you
   could not reach and why, never pass over it in silence.
4. Check what another agent reports, in the code or by running it, before you act on it.
5. Every guess or missing tool is a row in `FRICTION.md`. A stage ends with no `open` row there: each
   one closed as a check, a rule, a helper or a decision.

## Testing

- Run the tests of what you changed while you work, then `mix ci` once at the end. A test that passed runs again only when
  something under it changed. For what others call, check as much as it needs.
- No sleeps, retries or longer timeouts: wait on messages and telemetry (`docs/principles/testing.md`).
- **It works in a project**: a change others can see is tried once in a project that uses it (`.claude/skills/verify/SKILL.md`).
- **The truth test**: a stage that talks to an outside service is done only after its flow ran once against that service's test
  side. Here the truth is a browser for a web component and a device for a native one; say which you reached.

## Commits and the end of a task

The exact shapes are in `docs/contracts.md`; read it before the first commit.

- Read the open issues before starting, and name them in commits and PRs (`Fixes #N`, `Part of #N`).
- One open PR per repo; a new task is a commit in it: `type(scope): what the code now does`, staged by path. Never amend,
  force-push or rebase what is pushed: others build on it.
- Only the owner merges, releases or deploys.
- **A shared file for agents that changes or is added here goes to [my-ai-project-setup](https://github.com/shahryarjb/my-ai-project-setup) too, as a PR**: a skill,
  a hook, a check, a principle, a guide or a rule that holds in every project. The steps: `docs/contracts.md`, "A shared file changed".
- The commit that leaves a gap adds its `TODO.md` line; the one that fixes it removes the line.

## Task end

Commits, the check results, the guesses (rows in `FRICTION.md`), what is left, and a handoff
`docs/handoffs/YYYY-MM-DD-<task-slug>.md`. Before it, the list of `docs/contracts.md`, "Landing", is done.
