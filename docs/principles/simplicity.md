# Simplicity

1. **Think before coding**: state your assumptions, ask when a request can be read more than one way, and push back with reasons.
2. **The smallest change that does the job**: no unrequested features, abstractions or configurability. If 200 lines could be 50,
   rewrite. Validation, security and error handling are never what is cut.
3. **Find the place that exists** before you add a file or a module.
4. **An abstraction waits for its second real caller.** One caller gets a plain function.

## One copy of each helper

A function written the same way in two modules moves to `_helpers.ex` of the closest folder that holds every caller
(`MyApp.Accounts.Helpers`), and once that holds two topics or passes about 150 lines, to `__helpers/<topic>.ex` in its
place (`MyApp.Helpers.Secret`). A folder has one or the other, never both. Helpers are pure, with `@doc`, `@spec` and a
test at the mirrored path. The full rules: the `mishka-code-design` skill, `references/structure.md`.

## Dead code

- Delete what nothing uses, including code your own change left behind.
- Keep a public function that is deliberate API for other developers: it has a real `@doc`, or it is named in the README, guides, usage-rules or CHANGELOG. When unsure, keep it and ask.
- Thin wrapper modules get merged away.
