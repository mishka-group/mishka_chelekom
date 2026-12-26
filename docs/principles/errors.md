# Errors

- **An expected failure is a value, an unexpected one is a crash.** What a caller can act on is `{:error, reason}`. What nobody
  can act on is left to raise, and the supervisor starts the process again in a known state.
  Not when: a script or a mix task, where a clear message and a stop is the answer.
- **No `rescue`, `try` or `catch` on a path many users hit** unless nothing else works. It hides the cause and costs every caller.
  The one place for it is the edge where code of somebody else runs, such as a plugin: one failing part must not take the page down.
- **Never raise to steer.** A function that may fail has the form that answers a tuple, and `!` only for the form that raises.
  From: [Elixir's code and design anti-patterns](https://hexdocs.pm/elixir/design-anti-patterns.html).
- **`with` has one kind of failure.** When its `else` needs a clause for each step, the steps are made to answer the same shape in
  their own functions. From: [code anti-patterns](https://hexdocs.pm/elixir/code-anti-patterns.html), "Complex else clauses in with".
- **A check that fails refuses.** Whatever decides if something may happen answers no when it cannot decide.

## What a failure may say

- **Nothing of a person is written down when code fails**: a failure is logged with what kind it is and where,
  never with `Exception.format`, `Exception.message` or an `inspect` of a value; the same goes for telemetry
  metadata, job arguments and the text a page shows about a plugin.
- **A process that crashes writes its state, its last message and the arguments of the failed call to the log**, though no line of
  ours logs them. A secret in there sits in a struct whose `Inspect` hides it: that covers all three. `format_status/1` of the
  `GenServer` hides the state and the message alone, for what is not a secret but is about a person.
- A person reads a short sentence that says what to do next. The dump goes nowhere near them.
