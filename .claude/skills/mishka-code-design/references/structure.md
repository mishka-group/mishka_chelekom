# File and module layout

Read the repo you are in first. Its existing tree is the authority, and this file only summarises it. The repos are listed in `docs/STRUCTURE.md`. Read a local checkout or `deps/<repo>` when you have one, and GitHub otherwise.

## Shared rules

- **One concern per module, related code together.** A file holds one module and everything that belongs to its job. Don't split a concern across files, and don't keep a file that only forwards to Ash, mishka_installer or another module.
- **Shallow folders.** Use the double-underscore folders below for parts that belong to one owner; avoid deeper trees.
- **`__` folders sit beside what uses them.** The folder name drops its underscores in the module name:
  - `lib/app/resources/__changes/seal_secret.ex` → `App.Resources.Changes.SealSecret`
  - `lib/app/resources/__validations/status.ex` → `App.Resources.Validations.Status`
  - `lib/app/workers/__helpers/pipeline.ex` → `App.Workers.Helpers.Pipeline`
  - `lib/app/runtime/authoring/__strict/violation.ex` → `App.Runtime.Authoring.Strict.Violation`

  Folders in use: `__actions`, `__calculations`, `__changes`, `__checks`, `__embeddeds`, `__fragments`, `__mixins`, `__notifiers`, `__preparations`, `__types`, `__page` (one page's own forms and reads), `__validations`, `__helpers` (and the one-file `_helpers.ex`, below).
- **What other parts call stays at the top level.** Behaviours, events, provisioning and the domain stay there. What only one part uses moves into that part's `__` folder.
- **Shared helpers live in the closest folder that holds every caller.** A function written the same way in two modules moves out of both, to a helper:

  | Who calls it | Where it lives | Module |
  |---|---|---|
  | one module | stays a `defp` there | |
  | modules in one folder | `lib/app/engine/_helpers.ex` | `App.Engine.Helpers` |
  | modules in different folders | `lib/app/_helpers.ex` | `App.Helpers` |

  - Start with one `_helpers.ex`. When it holds two unrelated topics, or passes about 150 lines, split it into `__helpers/<topic>.ex` (`lib/app/__helpers/payload.ex` → `App.Helpers.Payload`) and delete the `_helpers.ex`. A folder has one or the other, never both.
  - Check Elixir, Ash and mishka_cms_core first; a helper exists only for what none of them already does.
  - Helpers are pure functions: no Ash reads, no Repo, no processes, no telemetry. Anything that reads data belongs on its resource, as a calculation, preparation or action.
  - One name per idea across the repo (`plain/1` always makes a value JSON-safe); two functions with the same name and a different job get different names instead.
  - Every helper has `@doc` and `@spec`, and a test at the mirrored path (`test/app/engine/_helpers_test.exs`).
  - A helper left with one caller goes back into that module as a `defp`; one with no caller is deleted.
  - The web app (`lib/app_web`) may call `App.Helpers`, never the other way. Helpers only pages use follow the same rules under `lib/app_web/`.
- **SPDX header on every file:** copy it from a neighbour, and keep REUSE (`REUSE.toml`, `LICENSES/`) passing.

## An extension (mishka_blog, mishka_document, mishka_cms_migration)

The tree, with what each folder is for: `docs/STRUCTURE.md`, "This project".

The CMS finds the routes by name: the host config lists the web namespace (`config :mishka_cms_core, extensions: [MishkaCmsCoreWeb, AppWeb]`) and the core mounts `AppWeb.Routes`. A new extension adds both on day one, with empty route lists until its pages exist.

**Visitor and buyer pages are CMS pages, not routes.** An extension ships what a visitor or buyer sees (storefront, library, account, thanks pages) as UI kit components in `priv/cms_ui_kits/<extension>.json`, and its installer creates CMS pages that use them, as mishka_blog and mishka_document do, so every site can change the address, layout and words. `routes(:public)` holds only actions that cannot be a page (a form POST, a session PUT); machine endpoints (downloads, exports, webhooks, an API) go in `routes(:api)`. Their URL prefix is an install-time option, because the routes are compiled into the host's router.

`mix.exs` takes Mishka siblings through `mishka_dep/2`. It uses the `../<name>` checkout when that is a git checkout, and Hex otherwise, so local work and CI each get the right one. A library that is being fixed alongside (for example guarded_struct) goes through the same helper.

## The engine (mishka_cms_core)

Areas live under `lib/mishka_cms_core/<area>/`: accounts, runtime, install, mail, notify, settings, ui_kit, sidebar, layouts and so on. Areas differ: `runtime/` holds the `resources/` with the `__` folders; `runtime/`, `mail/` and `notify/` have `workers/`. Web code lives in `lib/mishka_cms_core_web/`. Shared helpers include `provider_registry.ex`, `settings.ex`, `supervision.ex` and `extension_router.ex`. Look there before writing a helper.

## The builder (mishka_cms_builder)

- `lib/mishka_cms_builder/`: editor session, placement, palette.
- `lib/mishka_cms_builder_web/live/`: canvas and panels.
- `assets/js/`: hooks, tested with bun under `assets/test/`.

## The host (mishka_cms)

- The Phoenix app.
- `__extensions/<name>` folders hold symlinks to the sibling checkouts' `lib`, `config` and so on.
- `mishka_dep` takes Hex when `MISHKA_DEPS=hex`.
- `config.exs` lists `ash_domains`, the Oban queues and `:extensions`.
- The dev reloader doesn't recompile core: stop the server, run `mix compile`, then start it again.

## Naming

- Elixir conventions, plus one vocabulary per repo. Pick one word per idea and use it in code, docs, tests and the README.
- A family of modules of the same kind shares one entry point name and argument order. mishka_installer's plugins all expose `call/1`, and a helper family exposes one public `call`.
- Callbacks of a behaviour keep the same argument order in every implementation.
