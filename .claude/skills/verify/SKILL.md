---
name: verify
description: See a change to Mishka Chelekom working in a project that uses it, not only in its own suite. Use it after a change to a public function, an option, a DSL, an error or a mix task and before saying it works, or when someone asks to run, try, check or show it.
---

# See it work

A green suite says the code does what its tests ask. This says a project can use it.

## 1. Try it as a caller

For one function or a DSL, a script is enough. Run it outside this folder, so only what the package ships is there:

```elixir
Mix.install([{:mishka_chelekom, path: "<the path of this checkout>"}])

# the example of the docs of what you changed, then the same with a wrong input
```

For a mix task, make a new project in a temporary folder, add this checkout as a `path:` dependency, and run the task twice: the
second run changes nothing.

What a component does is seen in one of the two apps, not in a script:

- **Web, styled and headless**: `cd development/web && bin/setup.sh` once, then `mix phx.server` and
  `http://localhost:4002/showcase`. The app holds generated copies: after a change to a template generate them again (the commands are
  in `development/web/idempotency_check.exs`). Look at it in light and dark, narrow and wide, right to left, and with the keyboard alone.
- **Native**: `development/mob`, on an emulator or a phone, with `mix e2e <name>`. How: `docs/agents/mob.md`.

## 2. Try it wrong

An empty input, a wrong type, an option that does not exist, a dependency that is not there. The error says what to do, in words of
the caller and not of our code.

## 3. Try who already uses it

When what others call has changed: compile one Mishka repo that uses it against this checkout (`docs/STRUCTURE.md` says who), and run its
tests of that part. Leave no local line behind in that repo.

## 4. Show it

The script and what it printed, the wrong inputs and their errors, the repo you compiled against it, and what you did not try.
