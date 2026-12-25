# The map: our repos, and where a file goes

Two questions: **which repo** holds the thing, and **which folder** of this one. Read it before you add a file, a folder or a
dependency, and before you write something another repo may have already.

## The repos

All on `https://github.com/mishka-group/<name>`. To read one: a sibling checkout (`../<name>`) first, then `deps/<name>`, then GitHub.

| Repo | What it is for | Go there when |
|---|---|---|
| **The CMS** | | |
| `mishka_cms` | the Phoenix app that people run: config, installed extensions, demo image, the shared CI workflows | wiring an extension in, CI |
| `mishka_cms_core` | the engine: sites (tenants), accounts, permissions, settings, runtime pages and components, translations, mail, notifications, jobs | anything every extension needs; the reference for patterns |
| `mishka_cms_builder` | the visual editor of pages, layouts and components | the canvas, its panels, drag and drop |
| **Extensions of the CMS** | | |
| `mishka_blog` | posts, bloggers, comments, ratings, feeds | the reference for an extension |
| `mishka_document` | versioned docs in many languages, with reviews | the reference for an extension |
| `mishka_automation` | workflows, AI models and agents, MCP, channels, knowledge | anything with AI: other extensions ask it |
| `mishka_commerce` | the shop: products, stock, carts, orders | selling; still being built |
| `mishka_cms_migration` | brings a WordPress site into the CMS | imports from another system |
| `mishka_cms_auth_google`, `_github`, `_slack`, `_discord` | one sign-in provider each, as a plugin | the smallest real examples of a plugin |
| **Libraries, usable without the CMS** | | |
| `mishka_installer` | plugins, events and hooks | an extension point |
| `mishka_gervaz` | admin tables and forms as a DSL on Ash resources | a table, a form, a field type, an error a person sees |
| `guarded_struct` | structs with validation, sanitizing and nesting | the shape of an input, an option or an answer |
| `mishka_pay` | payments: Stripe, PayPal, more as plugins | any payment; the model for a package's `mix ci`, `AGENTS.md` and test kit |
| `mishka_slug` | slugs that keep the script of the language | an address made from a title |
| `mishka_chelekom` | UI components for Phoenix and LiveView | a component; also how we write Igniter tasks |

Private repos are not listed here, since this page may stand in a public one.

### Who depends on whom

```
guarded_struct
  ├─ mishka_installer ── mishka_pay
  ├─ mishka_slug
  └─ mishka_chelekom
mishka_gervaz

mishka_cms_core          uses installer, guarded_struct, gervaz, slug; so do most extensions
  ├─ mishka_cms_builder
  ├─ mishka_cms_auth_*
  └─ the extensions      blog, document, automation, migration; commerce also uses pay
        └─ mishka_cms    the host; ships with the builder, blog, document and the sign-ins
```

A dependency points up in this tree, never down: the core knows no extension, and a library knows no CMS. What two extensions
share goes into the core or a library. One extension reaches another as an optional dependency only: through its events, or with
modules that are compiled only when the other one is there. Such optional ones today: automation knows the builder, migration the blog.

## This project

```
mishka_chelekom/
├── AGENTS.md                    the rules, read first; CLAUDE.md, GEMINI.md, .cursorrules only point to it
├── README.md                    what a person gets, how to install, and how to add a component
├── GLOSSARY.md                  one word for one idea
├── FRICTION.md  TODO.md         what an agent had to guess; the known gaps
├── CHANGELOG.md  SECURITY.md
├── MCP.md                       the MCP server: how an agent is connected to it
├── usage-rules.md, usage-rules/ for who builds on this package: components/, headless/, mob/, js/, docs/, mix-tasks.md; ships with it
├── documentation/dsls/          the page of the Kit DSL, written by a task
├── dependency-rules.md          for links to the rules of the dependencies; none yet
├── mix.exs                      plain Hex requirements; the `ci` and `cms.kits` aliases
│
├── lib/
│   ├── mishka_chelekom/
│   │   ├── generators/          what the tasks share: core, assets, npm, the import macro, mob
│   │   ├── kit/                 the Kit DSL: a project's own variants, colours and sizes over the components
│   │   ├── cms_bundle/, cms_bundle_exporter.ex   a kit as the JSON the CMS installs
│   │   ├── mcp/                 the MCP server that tells an agent about the components
│   │   └── config.ex  css.ex  overrides.ex  presets.ex   a project's settings, class merging, its replacements, sets of components
│   └── mix/tasks/               the generators and the other tasks
├── priv/
│   ├── components/  headless/   the web components: <name>.eex the template, <name>.exs its options and docs facts
│   ├── mob/                     the native ones, derived from development/mob; never edited by hand
│   ├── assets/js/  assets/css/  hooks, engines and their tests; the theme
│   ├── demos/  showcase/  showcase_headless/   examples: LiveViews, and JSON for a page builder
│   └── cms_ui_kits/             the two built kits; never edited by hand
├── test/
│   ├── mishka_chelekom/  mix/tasks/   the same paths as lib/; agent_files_test.exs keeps the files for agents true
│   └── support/                 agents/testing.md says what is in it
├── development/
│   ├── web/                     a Phoenix app that shows the web components, on port 4002
│   └── mob/                     the native app where the mobile components are made (agents/mob.md)
│
├── docs/
│   ├── INDEX.md                 every page, start here
│   ├── STRUCTURE.md             this page
│   ├── principles/              how we write Elixir in any project
│   ├── agents/                  how it is done here, one topic a page
│   ├── adr/                     decisions, with their reasons
│   ├── artifacts/  handoffs/    illustrated guides; work passed on
│   └── REVIEW.md  contracts.md  guardrails.md
├── .claude/
│   ├── skills/                  the steps of a job
│   ├── hooks/                   stops commands that lose work
│   └── settings.json            what an agent may do
├── .github/                     CI and release, callers of the shared workflows, small ones of its own, and scripts/ for their jobs
├── .githooks/                   the check before a commit, the notes before a push
└── LICENSES/  REUSE.toml        the licence of each file
```

## Where does it go?

| You have | It goes to |
|---|---|
| a new web component | `priv/components/<name>.eex` and `.exs`, or `priv/headless/`; its demo, its page in `usage-rules/`; the steps are in `README.md`, "Contributing" |
| a new native component | `development/mob/lib/mishka_mob/components/`, then `mix mishka.mob.sync` ([agents/mob.md](agents/mob.md)) |
| JavaScript of a component | `priv/assets/js/`, named in the `.exs`; its test beside it |
| a colour or a size every component shares | `priv/assets/css/theme.css` |
| what two generators do | `lib/mishka_chelekom/generators/` |
| a task a person runs | `lib/mix/tasks/`, an `Igniter.Mix.Task`; its page: `usage-rules/mix-tasks.md` |
| something an agent asks about a component | a tool or a resource in `lib/mishka_chelekom/mcp/` |
| a rule for agents | the page of its topic; one line in `AGENTS.md` only when every task needs it |
| a reason somebody will ask for | a decision in `adr/` |

How a folder with `__` names its module, the rules for helpers, and the trees of the core, the builder and the host: the
`mishka-code-design` skill, `references/structure.md`.
