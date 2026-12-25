# Testing

Tests prove behaviour, not exact output. Each test checks what the code does: a dry run writes nothing, a re-run doesn't duplicate, one site can't see another's data, a user without permission is refused. Assert on results and meaning, not on whole strings or markup.

- **No sleeps, retries, polling loops or longer timeouts.** A test that waits on a process by time locks and flakes under load. Wait on the real thing:
  - a sync call to the process (a `GenServer` call returns after its `handle_continue`);
  - `Process.monitor` with `assert_receive {:DOWN, …}`;
  - a PubSub broadcast, message or telemetry event the code sends (add one when the code sends none);
  - running Oban jobs inline.

  A flaky test gets a deterministic fix, proven with `mix test <file> --repeat-until-failure 300`.
- **Write the code so a test can see it.** Return what happened, emit a telemetry event at each step worth checking, take the clock or the HTTP plug as an option. A test that can only compare printed output means the code needs a seam.
- **Watch the time.** Note how long the suite and each file take. A file that takes seconds when its neighbours take milliseconds is a finding: find the sleep, the real network call or the process it waits on.
- **Test against the real external system.** Mocks replay responses recorded from it.
- **Run only the tests your change touches while working, then the full gate once:** `mix ci`, and the gate of the app under `development/` you touched, `mix precommit` in its folder.

## How much to run

- Run the tests of what you changed while you work, then the full gate, `mix ci`, once at the end and
  before the push. Run a test that passed, or a benchmark, again only when something under it changed or
  you are asked: it costs minutes and tells nothing new.
- For a migration, money, a permission, site isolation, or a bug that is hard to repeat, check as much as
  it needs: there a miss costs more than the time.
- Run `mix test --slowest 10` once on what changed; a slow test is found, its cause named and refactored
  before the commit.
- `async: true` unless the test changes something every test sees.
