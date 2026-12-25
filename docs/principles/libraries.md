# Libraries

## Before you write a helper

- **Read the newest docs first**: before writing Elixir, Phoenix, LiveView, Ash or any extension
  code, read the docs of the version in `mix.lock` (its usage rules,
  hexdocs.pm; `mix usage_rules.search_docs <query> -p <package>` where a project has `usage_rules`). Never write an API from memory. The package's usage rules are in
  `deps/<package>/usage-rules.md` and `usage-rules/`.
- **Read the library's source before writing a helper for it**: before any helper, wrapper, query, worker, check or plugin
  around a library, look in `deps/<pkg>` and its companions (Oban Web and Oban's plugins for Oban, the Ash extensions and their guides for Ash, Phoenix, LiveView, Req)
  for what already does it. When it exists, call it. When it does not, take the shape of how they solved the nearest problem,
  so ours reads like theirs. The commit or the handoff names what you checked (`deps/oban/lib/oban/...`).

## Versions

- **Newest versions**: every dependency at its newest release. A pinned commit moves forward only in its own commit, after the newer one compiles and the suite
  passes.
- **Dependencies are always the newest release.** A PR that touches `mix.exs` or `mix.lock` runs `mix deps.update --all` and `mix hex.outdated --all`.
- **How to update:** set each requirement to the newest minor on hex.pm (`curl -s https://hex.pm/api/packages/<name>`), then run `mix deps.update --all`. The lock then carries the newest patch, so the patch is never written in `mix.exs`.
- **How to write a requirement:** use the minor only, as in `{:jason, "~> 1.4"}` or `{:ex_doc, "~> 0.40", only: [:dev, :test], runtime: false}`.
- **Never write `"~> 1.4 and >= 1.4.5"`.** `~> 1.4` already lets the lock take 1.4.5 or newer, so the `>=` part adds nothing and only makes the next bump harder.
- **A patch floor only when the code needs it:** if our code calls something that first shipped in a patch release, write `"~> 1.4.5"`. Remember that this also caps the dependency below 1.5.
- **`>=` only for a range that spans minors:** when we must keep working with an older minor for a long time, write for example `">= 1.3.0 and < 1.5.0"`.
- **Overrides:** `override: true` is used only when an upstream library blocks the newest release. The line carries `# TODO: drop override after <library> allows <version>` and is removed once upstream releases.
