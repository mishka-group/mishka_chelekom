# Principles: how we write Elixir

What holds in any Elixir project of ours, one topic a page. How it is done in Mishka Chelekom is in `docs/agents/`.
Read the one page your task needs, not all of them.

| Before you | Read |
|---|---|
| add a feature, an option, an abstraction or a helper | [simplicity.md](simplicity.md) |
| use a library, wrap one, or change a dependency | [libraries.md](libraries.md) |
| name, pipe, return or document something | [style.md](style.md) |
| decide what a value looks like, or take one in from outside | [data.md](data.md) |
| write `rescue`, an error tuple or a log line of a failure | [errors.md](errors.md) |
| start a process, or call one from many places | [processes.md](processes.md) |
| emit or name an event for operators and tests | [telemetry.md](telemetry.md) |
| write a test, or meet a slow or flaky one | [testing.md](testing.md) |
| make something faster, or write code many users hit | [performance.md](performance.md) |

## What wins

1. A decision in `AGENTS.md` or an ADR that names the owner and a date.
2. The `mishka-code-design` skill, then the hard rules of `AGENTS.md`.
3. These pages.
4. A book, an article, or what you remember.

When two of them disagree, follow the higher one and write the two lines in `FRICTION.md`.

## A page stays useful when

- it has one topic and at most 600 words: a longer one is split by topic;
- each line changes what we would write by default. What everybody does anyway is left out;
- it gives one answer. Two answers are a decision still to be made: ask the owner;
- it has its line in the table above, and `AGENTS.md` says when to open it;
- a rule that Credo or a test can hold becomes that check, and the page only names it.

`test/mishka_chelekom/agent_files_test.exs` holds the length and the lines.
