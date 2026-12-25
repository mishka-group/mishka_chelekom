# Refactor before you add

Read this when a change seems to need new files, when a module or folder keeps growing, when you
refactor, or when a library is being shaped into a framework or SDK that other developers extend.
The rule behind every pattern here: move code into a place that already exists (an Ash action, the
one registry, the domain, a contract's own folder) before you create a module for it. Most of it
holds for any Elixir project; the CMS-specific parts are marked.

## Steps of a layout refactor

1. **Map by audience.** List every module and give it one audience: public API (what other
   developers call), plugin author (contracts, test kit), internal (one part uses it), dev (seeds).
   Done when no module has two audiences and none has none.
2. **Show the tree first.** Draw the before/after tree for the owner, deleted in red and added in
   green, folders included, with the file count before and after. Done when the owner approved it.
3. **Move, one idea per commit.** Then run: `mix compile --warnings-as-errors` in dev and test,
   `mix format`, credo, dialyzer, the touched tests, the full suite once, and a grep for every old
   module name in `lib`, `test`, `config`, docs, `AGENTS.md`, GLOSSARY and the host app. Done when
   no old name is left and nothing of ours warns.

## Where code goes instead of a new file

| You are about to write | Put it here instead |
|---|---|
| A service module around a resource (`Triggers.fire/2`, `Connections.sign/3`) | An action on the resource: a **record (update) action** when it acts on one row, so the policy sees the row; a **generic action** otherwise. The body is `resources/__actions/<name>.ex` (`use Ash.Resource.Actions.Implementation`), the call is the domain's code interface. |
| A registry beside a contract (`StepTypes` beside `StepType`) | The one registry (`Plugins.all(kind)`, `Plugins.fetch(kind, key)`), one clause per kind. |
| A behaviour whose callbacks mostly return constants, plus a registry reading them | A guarded_struct contract: a `guardedstruct` block with `callback`s. `use Kind, key: ..., label: ...` is built at compile time, `info/0` gives the translated values, `__contract_values__/0` the raw ones for lookups (no gettext), `using: {Mod, :fun}` adds another `use` (for example `Jido.Action`) so a plugin still writes one line. |
| A module that only forwards | Delete it and call the target. |
| A helper only one page uses | That page's `<kind>/__page/` folder (`Workflow.Page.Table`). |
| A module only one section uses | That section's folder (`settings/`, `engine/`). The root keeps the domain and what several parts call. |
| A child of a module (`X.Settings`, `X.Info`) | X's own file. |

Core implementations of a contract are named under it and live one per file beside it:
`connection_kind.ex` plus `connection_kind/bearer.ex` gives `ConnectionKind.Bearer`. A plural twin
namespace (`ConnectionKinds.Bearer`), a `kinds/` folder and several modules in one file all hide
where a module lives.

## The public API of a library others extend

- **The Ash domain is the API.** Every action a developer calls has a code interface there.
- **`defdelegate` on the domain only for the few entry points that are not resource actions** and
  that plugin authors need (`signal/4`, `plugins/1`, `plugin/2`, `plugin_infos/1`). A delegate per
  helper is not an API, it is a second name for the same thing.
- **Name the extension words once, in GLOSSARY.md.** In Automation a *plugin* is a module of one of
  the kinds and a *hook* is a `use MishkaInstaller.Event.Hook` module (in `hooks/`). A repo without
  kinds keeps its hook modules in `plugins/` (mishka_blog).
- **Every kind's core list goes through an installer event** (CMS), so a plugin can add a module,
  replace a core one by key, or drop it.
- **Event names and page keys live in one module** (`Events`), never as strings scattered in code.
- **Ship the test kit in `lib/<app>/test/`**, the way Igniter ships `Igniter.Test`:
  `Test.Case` for the repo's own suite and a plugin author's, `Test.PluginCase`
  (`use ..., kind: :join_rules, module: MyPlugin`) that checks a kind's contract in one line, and a
  `Test.Factory`. Document it in `docs/testing-plugins.md`.
- **Dev seeds build through `use Ash.Generator`** (`changeset_generator`, `seed_generator`). Name
  every action argument in the defaults, or the generator invents one (a random `owner_id`).

## Permission sweep (CMS)

Reuse what the CMS already has before writing a check, and show the owner any extension first.
Every action a person can call, reads and generic actions included, passes three layers:

1. **Area**: core's `MishkaCmsCore.Accounts.Checks.AccessPermissions` with the
   `admin:dashboard:<ext>:*` permission and its `admin:api:` twin.
2. **Site**: `site_id == actor(:site_id)`; a master has `site_id` nil and passes.
3. **Record role**: the extension's own filter check (Automation's `ProjectRole`:
   viewer < runner < editor < publisher), which is why an action on one row is a record action.

Actions only the system calls (jobs, triggers) get no policy for people. Look for the usual holes: a
read or destroy that crosses sites, a generic action that takes an id and never checks it, an
action a person should not reach at all.

## Transactions and side effects

- A record another create needs, whose failure must show as a form error (an identity), is made in
  `before_transaction`, not in a nested transaction.
- Counts, broadcasts and mail go after commit: a notifier (dropped on rollback) or
  `after_transaction`.
- A library gets its repo at runtime, `AshPostgres.DataLayer.Info.repo(Resource, :mutate)`. A
  compile-time `@repo` from `Application.compile_env!` warns "Repo.query/2 is undefined" inside a
  host, because the host compiles its Repo after its dependencies.

## LiveView links across live_sessions

A link into a page of another `live_session` (the builder, any standalone page) is `href` or
`redirect`; `navigate` and `push_navigate` are refused there and the browser falls back to a page
load, logging "navigate event ... failed because you are redirecting across live_sessions". Let one
helper decide (`Routes.link_to/1` answering `%{href: path}` or `%{navigate: path}`, or
`Phoenix.LiveView.navigation_type/2` when a socket is at hand), and use it in the UI adapter's
`nav_link` too, since gervaz row links navigate live.

## Gotchas of mechanical moves

- A module's behaviours: `Keyword.get_values(mod.module_info(:attributes), :behaviour)`.
  `attrs[:behaviour]` gives only the first `@behaviour`.
- guarded_struct's `main_validator` sees raw input before defaults: read with `Map.get` and guards.
- Never remove "duplicate" aliases file-wide: each nested module has its own alias scope.
- macOS `sed` has no `\b`; use `perl -pi -e`. In a perl pattern escape `@` (`\@builder`), or it
  reads as an empty array and the replacement silently does nothing. Check `git diff --stat` after.
- A struct is not Access: match `%{key: value}` instead of `struct[:key]`.
- An editor's language server keeps its own build (Expert `.expert/build`, ElixirLS
  `.elixir_ls`): after moving modules a false "module is not available" warning means delete it.
- Renamed mishka_installer hooks need no cleanup script: boot drops hooks whose module is gone.
- A host that runs the library by path needs a recompile and restart before a browser check.
