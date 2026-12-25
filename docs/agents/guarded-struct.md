# guarded_struct: how Mishka Chelekom shapes data

Every new struct and every map-shaped value from outside is a guarded_struct. Never write `defstruct`, a hand-made `new/1`, or several small modules for one shape.
Read this page before you declare data; read the package's own rules before you use a feature.

There is one today: what `mix mishka.ui.add` fetches from another's repo, a component with its files, its options and its scripts
(`lib/mix/tasks/mishka.ui.add.ex`). It comes from the internet, so its shape is what stands between it and a project's files.

Not guarded_structs, on purpose: the entities of the Kit DSL (`lib/mishka_chelekom/kit/entities/`), plain structs that Spark fills and
checks by their schema, and the `.exs` beside a component, which is our own code and is held by
`test/mishka_chelekom/catalog_integrity_test.exs`.

The pattern to follow is Mishka Automation's (owner, 2026-12-22): one nested shape, made through `builder/1`, in place of
several small struct modules. When you touch a shape that is still several files, make it one and delete the rest. The large one to copy is
`mishka_automation/lib/mishka_automation/workflow/definition.ex`: a whole definition with its trigger, inputs, steps, edges and
limits, nested to the bottom.

## The rule

Hard rule 13 in full. **guarded_struct for every shape, in its advanced form**: every struct and map-shaped value, inside an Ash resource
(`GuardedStruct.AshResource`, `auto_wire true`) or outside it; never `defstruct`, a hand-made `new/1` or several small
modules for one shape. **The pattern of Mishka Automation with guarded_struct is always the preferred one** (owner,
2026-12-22): one nested shape made through `builder/1` in place of several small struct modules, so files go away. Look for
the option that says it before writing code. Which option, and where a shape belongs: `docs/agents/guarded-struct.md`,
before declaring data.

## Decide where a shape belongs

Take the first line that fits.

| The shape or the rule | Goes in |
|---|---|
| What a person writes in the Kit DSL | an entity of the DSL, with its schema |
| A file or an answer fetched from outside | one shape in the module that fetches it, its parts as `sub_field` |
| A rule that only checks or cleans one field | `derives:` on the field, or a `validator:` that is a function beside the data it knows |
| A map whose keys others choose | `dynamic_field` with a `validator:` that bounds it |
| A rule over fields always sent together | `main_validator` of the shape |


## Where the truth is

- The package's usage rules: `deps/guarded_struct/usage-rules.md` and `usage-rules/*.md` (local
  checkout: `guarded_struct/usage-rules/` in the `__extensions/` folder of the CMS checkout). One file per topic: `dsl`, `derive`, `conditional`,
  `core-keys`, `validators`, `ash`, `api`, `errors`, `extensions`.
- The runnable walkthrough: `guarded_struct/guidance/guarded-struct.livemd` in the same checkout.
- Docs: https://hexdocs.pm/guarded_struct.
- Mishka code that uses it: `mishka_cms_core/lib/mishka_cms_core/runtime/resources/page.ex` (in a
  resource, `auto_wire true`), `mishka_cms_core/lib/mishka_cms_core/sidebar.ex` and
  `ui_kit/contract.ex` (standalone).

## Pick the feature from the shape

| The data | Use | Not |
|---|---|---|
| A flat record with rules | `field` with `derives:` | `defstruct` + a `validate/1` |
| A record inside a record | `sub_field :x, struct() do … end` | a second module by hand |
| A list of records | `sub_field :xs, list(struct()), structs: true do … end` | `Enum.map` over a hand-made `new/1` |
| A shape already defined elsewhere | `field :x, struct(), struct: Mod` / `structs: Mod` | copying its fields |
| One key, several possible shapes (settings by their kind) | `conditional_field` with a `validator:` per child, `hint:` on each | `case` on a type key |
| Input that must not reach the struct (a confirmation) | `virtual_field` + `main_validator` | dropping it by hand later |
| Free-form, attacker-controlled maps (webhook payload, metadata) | `dynamic_field` (keys never become atoms) | `field :x, :map` |
| A value set by the system (id, slug, timestamps) | `auto: {Mod, :fun}` | setting it in the caller |
| A value copied from elsewhere in the input (site, actor) | `from: "root::site_id"` | copying it in the caller |
| A field allowed only with another one | `on: "path"`, or `domain: "!role=String[admin]"` to compare | an `if` in a validator |
| Unknown keys must be refused | `authorized_fields: true` on the section or the `sub_field` | `Map.take` |
| Rules across fields | `main_validator: {Mod, :fun}` | a check after `builder/1` |
| A rule used in many places | a derive extension (`use GuardedStruct.Derive.Extension`) | a copied validator |

## One shape, nested: not four modules

```elixir
defmodule MyApp.Example.Rate do
  use GuardedStruct

  guardedstruct authorized_fields: true do
    field :id, String.t(), auto: {Ecto.UUID, :generate}
    field :site_id, String.t(), from: "root::site_id", enforce: true

    field :kind, String.t(),
      enforce: true,
      derives: "sanitize(trim, downcase) validate(enum=String[flat::by_weight])"

    field :name, String.t(), derives: "sanitize(trim, squish) validate(string, not_empty, max_len=120)"

    sub_field :days, struct(), authorized_fields: true do
      field :from, integer(), default: 1, derives: "validate(integer, min_len=0, max_len=60)"
      field :to, integer(), default: 3, derives: "validate(integer, min_len=0, max_len=60)"
    end

    sub_field :places, list(struct()), structs: true do
      field :country, String.t(), enforce: true, derives: "validate(string, not_empty)"
    end

    conditional_field :settings, any(), priority: true do
      field :settings, struct(), struct: MyApp.Example.Flat,
        validator: {MyApp.Example.Checks, :flat}, hint: "flat"

      field :settings, struct(), struct: MyApp.Example.ByWeight,
        validator: {MyApp.Example.Checks, :by_weight}, hint: "by_weight"
    end

    dynamic_field :metadata
  end
end
```

`builder/1` returns `{:ok, %Rate{days: %Rate.Days{}, places: [%Rate.Places{}], …}}` or
`{:error, [%{field:, action:, message:}]}`. The submodules (`Rate.Days`, `Rate.Places`) are generated;
their types are linked in `t()`. Check every op above against `guarded_struct/usage-rules/derive.md` before copying:
the example shows the shape, not a tested contract.

- **One way in.** A page, an import, the API and a test all make a value through the same `builder/1`,
  so the same rules and the same errors apply everywhere.
- **A plugin brings its own settings module.** A kind that a plugin adds at runtime cannot be a
  `conditional_field` (its list is fixed at compile time): build its settings with the module the
  kind names. The same module makes the settings form, and the input of a tool or an API.
- **One shape to the bottom.** What a page edits whole is one shape, its lists and parts nested in it, and the rules
  between the parts (ids that are unique, a line that points at something there) are its `main_validator`: not checks in a
  page or a job.
- **A page shows its errors.** `{:error, [%{field:, message:}]}` goes to the field; the page has no rules of its own.
- **A list always answers a list**: a list `sub_field` says `structs: true, default: []`. Without the default a missing list
  is `nil`, and every reader has to ask.
- **What is stored was built.** Read a stored map back through the same `builder/1`, and prove it with a round trip: build,
  store, load, build again, equal. What runs later reads only the built shape.
- **Tests:** one builder test per kind, the rules between the parts, and the round trip.

## A main_validator sees the input, not the struct

Found in a sibling extension (guarded_struct 0.1.11, `runtime.ex` `build_prepared/2`):

- It runs **before** the fields' `derives`, on the values as given: a `type` of `" STRING "` is not
  trimmed or downcased yet. Clean what you compare inside the validator.
- It gets **only the keys the input has**: a missing key is not there with its default. Read with
  `Map.get(attrs, key)`, never `%{attrs | key: …}` or a pattern on the key.
- It gets `sub_field` and `structs:` data as they were given, not built, and a `sub_field` with `default: %{}` is
  built only when the key was sent; when it is missing the struct holds the raw `%{}`. So a part
  that must always be built is a plain `map()` field the main validator builds with its own
  module.
- When a rule needs the built children
  (unique names across a list), make the slot a plain `list()` field and build each item in the
  main validator with the child module's `builder/1`.
- Declare a field's type as a type, `String.t()` or `boolean()`, not `:string`: the second argument
  is the typespec, and `:string` makes it the atom, which Dialyzer then reports.

## Rules

1. Sanitize, then validate, in `derives:`; never in the caller, a LiveView or a controller.
2. Nest with `sub_field` / `structs: true` / `conditional_field`; split into its own module only
   when another shape reuses it, then point at it with `struct:` / `structs:`.
3. Every input from outside (webhook, import, API) passes `authorized_fields: true` and
   `dynamic_field` for its free-form part.
4. Errors stay in guarded_struct's shape (`{:error, [error_map]}`); show them with their `field`.
5. A rule needed twice becomes a derive extension, not a copied `validator:`.
6. `Module.builder/1` is the only way to make the struct; never `%Module{}` with raw input.
7. The one `defstruct` a repo may have is a wrapper that must not print or travel, as one round a secret, with no
   rules. It is no model for data.
