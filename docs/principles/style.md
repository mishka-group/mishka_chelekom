# Style

## Names

- Elixir naming, and one fixed vocabulary per repo: never two words for one idea.
- Modules of the same kind share their entry point and argument order. mishka_installer gives every plugin `call/1`; a helper family gets one public `call`.

## Shape of a function

- **Pattern matching first:** multi-clause functions, matching in function heads and guards, and `with` for the happy path. Prefer these over `if`, nested `case`, `cond` and `Map.get` chains.
- **Pipes first, fewer names:** the value a function works on flows through `|>` from its first line to its last. A temporary name that only feeds the next line (`new_conn = put_status(conn, 400)`, then `json(new_conn, body)`) becomes a pipe, and a small `if` that builds a value becomes a function head or a plain literal. The shortest correct code wins, as long as it stays safe:

  ```elixir
  def refused(conn, id, code, sentence) do
    body = %{"jsonrpc" => "2.0", "id" => id, "error" => %{"code" => code, "message" => sentence}}

    conn
    |> Plug.Conn.put_status(400)
    |> Phoenix.Controller.json(body)
  end
  ```

  A name stays when it says something the pipe cannot: a value used twice, a step a reader must see by name, or the result a wrapper returns (below).
- **JSON is Elixir's own `JSON` module** (Elixir 1.18+, built on OTP's `:json`), never `Jason`: `JSON.encode!/1`, `JSON.decode/1`, `@derive JSON.Encoder`. Pretty output uses `:json.format/1`. A library that still asks for Jason (a `Jason.Encoder` it calls, a `json_library` option) keeps it only at that edge.
- **Name the result, then return it:** a pipeline is never written inside a tuple or as a call's argument. Bind it to a name first, then return the tuple:

  ```elixir
  new_socket =
    socket
    |> stream_insert(:customers, removed, at: 0)
    |> select(removed.id)
    |> say(:info, "Customer deleted on Stripe.")

  {:noreply, new_socket}
  ```

  The same goes for `{:ok, ...}`, `{:reply, ...}` and any other wrapper.

## Docs, not comments

- Explain in `@moduledoc` and `@doc`, saying what a developer needs to know, never the history of a change. Code comments inside function or action bodies are not the style, and none stands above a `defp`: a clear name says what it does, or a `@doc` on the function that calls it.
- No comments on the dependencies in `mix.exs`, and none inside a list or a map anywhere. Say why a dependency is there in the PR or the CHANGELOG. A line that will be removed soon may carry `# TODO: <what to do>`, and only that.
- Match the repo's existing tone. In mishka_gervaz that means sentence case with no ALL-CAPS lead phrases.
- Spark DSL docs (`documentation/dsls/DSL-*.md`) are generated with `mix spark.cheat_sheets`, never edited by hand.

## The skill beside this page

The code style is the `mishka-code-design` skill, always: its `SKILL.md` and the reference for the area, before
writing or changing any Elixir here, even a small fix. An old comment is put right when its code changes anyway, not in a sweep.
The skill is a copy of the shared one and holds everything of the core's and the other extensions'; when a newer copy lands in
any public Mishka repo, bring it here in its own commit, with no private repository named.

## Erlang

Write Elixir. An `.erl` file in `src/` is for what only Erlang can do, and its moduledoc says what that is. Format it with
`mix erlfmt --write <file>.erl`; the commit hook checks a staged file. The one
file here, `development/mob/src/mishka_mob.erl`, came with the Mob app and starts it on the device.
