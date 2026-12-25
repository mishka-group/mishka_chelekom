# Generators, macros and DSLs

Hard rules 12, 15 and 16 in detail: which Igniter task makes what, and what a macro or a DSL needs. Read it before you
add a dependency, a mix task, a macro or a DSL.

- `mix.exs` and `mix.lock` are committed together.
- Before Igniter code, read the tasks that are here: the other Mishka repos learn from them.
- `mix.exs` takes every dependency from Hex.

## The rules

Hard rules 12, 15 and 16 in full.

- **Generate with Igniter, never by hand or with plain mix**: every project, dependency, resource,
  domain, migration and install step comes from an Igniter task, never `mix new`, `mix phx.new` alone or a hand
  edit of `mix.exs`. **Every mix command we ship is an `Igniter.Mix.Task`** (owner, 2026-12-21), never a bare
  `Mix.Task`; only a check that writes no file, such as a Credo or CI task, may be one, and it says why. Edit
  what the task wrote; never write a migration or a snapshot yourself. The task for each, and what to read
  before writing Igniter code, are below. The task also does the wiring a hand edit forgets. Here the
  plain ones are `mishka.assets.install` (runs the package manager), `mishka.mcp.server` (starts a server) and `mishka.ui.tty.check`.
- **Spark DSLs are kept current before every commit.** A change to a DSL of ours is committed with its formatter
  entry, cheat sheet and doc links (the commands are below). `mix ci` does not check them yet (`TODO.md`), so it is yours to run
  them.
- **Every macro is a Spark DSL, an Ash extension when it can be** (owner, 2026-12-21: in every place that
  needs one): a DSL, a `use` that writes code
  or any `defmacro` that declares something is built with Spark (`Spark.Dsl`,
  `Spark.Dsl.Extension`: sections, entities, transformers, verifiers, an `Info` module), never
  hand-written macros. When it configures a resource or a domain, make it an Ash extension
  (`extensions: [...]`), as `GuardedStruct.AshResource` and `MishkaGervaz.Resource` are. Plain
  `defmacro` stays only where Spark has no place (an `ExUnit.CaseTemplate`, a one-line guard).
  Then rule 15 applies. Here
  the DSL is `kit do … end` of `MishkaChelekom.Kit.Dsl`; the plain macros are the `use` of `MishkaChelekom.Overrides`, and the import
  macro a generator writes into a project.

## Which task

- a project: `mix igniter.new <name>` (Phoenix: `mix igniter.new <name> --with phx.new`);
- a dependency: `mix igniter.install <package>` (it runs the package's own installer);
- a new mix task of our own: `mix igniter.gen.task`.

Run with `--dry-run` first when the change
is large.

## Before writing Igniter code

**Before writing any Igniter code** (our own task, an installer, a generator), read the
nearest task in `lib/mix/tasks/` (`mishka_chelekom.install.ex`, `mishka.ui.gen.component.ex`, `mishka.ui.add.ex`,
and the rest) with its tests in `test/mix/tasks/`, and the Igniter docs (https://igniter.hexdocs.pm/readme.html).

## A generator of this repo

- What the tasks share is in `lib/mishka_chelekom/generators/` (`core.ex`, `assets.ex`, `npm.ex`, `import_macro.ex`, `mob.ex`); a task is a thin
  front of it.
- **A second run changes nothing.** `development/web/idempotency_check.exs` holds it for the whole set, in CI.
- **A project's file is not written over unseen**: Igniter shows the diff and asks, unless `--yes` was given.
- A template must pass the project's formatter on every Elixir we support, with a prefix and without one: tests in
  `test/mishka_chelekom/` read every template.
- An option of a task is in its moduledoc and in `usage-rules/mix-tasks.md`.

## A macro

Every macro that declares something is a Spark DSL, an Ash extension when it can be (rule 16). There is no Ash here, so ours is a
plain Spark one.

## The DSL of this repo

One: `MishkaChelekom.Kit.Dsl` (`lib/mishka_chelekom/kit/dsl.ex`), with its entities, transformers, verifiers and `info.ex` beside it. After a
change to it, run and commit what they write:

```bash
mix spark.formatter --extensions MishkaChelekom.Kit.Dsl
mix spark.cheat_sheets --extensions MishkaChelekom.Kit.Dsl
mix format
```

## Usage rules of a library

Before using a library, read its rules, in `deps/<package>/usage-rules.md` and its `usage-rules/` folder when it ships them.
`dependency-rules.md` will link them all once the project has `usage_rules` (`TODO.md`); the list stays on that page, never in
`AGENTS.md`, which every session loads.
