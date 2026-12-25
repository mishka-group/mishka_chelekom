# Data

- **A shape has a name and is checked where it comes in**: a form, a webhook, a job's arguments, a plugin's answer. Behind that
  edge code trusts it and matches on it. How we declare one: guarded_struct, `docs/agents/guarded-struct.md`.
- **States that cannot be are not writable.** Two booleans that cannot both be true are one field with named values:

  ```elixir
  # good
  %{status: :paid}

  # bad: what is paid and cancelled at once?
  %{paid?: true, cancelled?: true}
  ```

  From: [design anti-patterns](https://hexdocs.pm/elixir/design-anti-patterns.html), "Boolean obsession".
- **A key that must be there is read so that its absence fails**: `map.key` or a match. `map[:key]` is for a key that may be
  missing. From: [code anti-patterns](https://hexdocs.pm/elixir/code-anti-patterns.html), "Non-assertive map access".
- **A text from outside never becomes a new atom.** Atoms are not freed. Look the text up in the list of allowed values. From the
  same page, "Dynamic atom creation".
- **A value with a unit carries it**: an amount its currency, a duration its unit in the name (`timeout_ms`).
- **One fact has one home.** What can be worked out from other fields is worked out, unless measuring says otherwise.
