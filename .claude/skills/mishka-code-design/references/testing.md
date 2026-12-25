# Testing

Copy the repo's test support (`DataCase`, factories, test plugins) and the style of its nearest test file.

## What a test proves

A test checks behaviour: what the code does for a user or a caller.

- A dry run writes nothing.
- A re-run updates and doesn't duplicate.
- A record edited by a person is kept.
- Site B can't see site A's records.
- A user without the permission is refused.
- An event fires with its documented payload.
- A failure is recorded with a reason.

Assert on outcomes and meaning: status, counts, which records exist, error type and field. Don't assert on exact strings, full markup or the order of unrelated output. A loose match (`=~ "already redirects"`) is enough where wording may change.

## Waiting without timeouts

A test that waits on a process by time (a sleep, a `receive … after`, a `Task.await` or `GenServer.call` with a long limit, a bigger `assert_receive` timeout) is a flaky test: on a busy machine the work takes longer than the guess, and while it waits it can hold a sandbox connection or a lock the work itself needs. Never use `Process.sleep`, retry or poll loops, "eventually" helpers or a raised timeout. Make the code announce the moment, and assert on that message:

- **A record or a state that changes:** subscribe to its PubSub topic (`Phoenix.PubSub.subscribe/2`, the resource's `Ash.Notifier.PubSub` topic) before the action, then `assert_receive` the broadcast.
- **A process that sets up in `handle_continue`:** call it once with any sync call. The reply comes after `handle_continue` has run. For example, call the Oban producer before sending it signals.
- **A process that must be done:** `Process.monitor` with `assert_receive {:DOWN, …}`, or `:sys.get_state/1` as a barrier.
- **Asynchronous work that announces itself:** wait for the message or telemetry event it sends. If it sends none and a test needs it, add a telemetry event to the library code.
- **A limit or a delay** (a timeout, a retry wait): never let the test sit through it. Give the code a value of 0 (or the smallest) and assert on the telemetry event that reports the decision, such as the `:wait` it chose or the `:outcome` it ended with. See `docs/principles/telemetry.md`.
- **Jobs:** Oban `testing: :manual`, then `perform_job`, `Oban.drain_queue`, or AshOban's `assert_triggered`.
- **Plugins:** core's `Test.Installer.await/1` and the repo's `register_plugin!` helpers.

A flaky test gets a deterministic fix, and sometimes the race is in the library code. Prove it with `mix test <file> --repeat-until-failure 300`. To flush out races, also run it under load (`ELIXIR_ERL_OPTIONS="+S 2:2"` plus CPU load).

## External systems

Test against the real thing: for example a real WordPress in Docker, seeded with realistic data. Unit tests replay responses recorded from it, and integration tests tagged for the live service are excluded by default. Never hand-write mock JSON that the real system wouldn't send. Scrub secrets from recordings.

## Fast and reliable

A suite is fast when most tests run at once and none repeats slow work. Core's `DataCase`, `Test.Factory`, `Test.Boot` and `Test.KitBundles` are the model; copy their shape into a repo that lacks it.

### Run tests at once

- **Async by default.** `use <Repo>.DataCase, async: true`. Every test builds its own records (core's `create_site!/1`) and reads only those: a read of "all pages" filters to the test's own site.
- **Each process reaches the sandbox through `$callers`** (a `Task`) **or `Ecto.Adapters.SQL.Sandbox.allow/3`.** Shared mode serialises the suite.
- **State of the node goes in a small sync module tagged `:global_state`:** application env, `:persistent_term`, stopping a supervised child, a plugin, the master site (there is one per database), a global record (`site_id: nil`), a setting written then read back (it goes through the cache's listener process), and DDL (`ALTER TABLE` or a rename locks the table for every other test). Split the one test that needs it out of its async module instead of making the whole module sync.
- **A site admin signs in on its own site's host** (`build_conn_for_host(site.host)`), not on a master `localhost` site. Only a master needs the master site, so a master's page stays sync.
- **Sites come from `create_site!/1`.** A site made through the action itself lands in `SiteState` and stays there after an async test.
- **Clean node-wide entries when the test ends.** A cache row, a loaded module or a registry entry that a test made outlives the sandbox rollback. Remove it in `on_exit` (core's `create_site!/1` drops the site from `SiteState`), so the next async test does not meet it.
- **Nothing an async test writes is unique across tests.** A fixed value in a unique column (a name, a host, an email) makes a second async test wait for the first one's whole transaction, and two such values taken in opposite orders deadlock. The factory gives every default a node-unique value (`System.unique_integer([:positive, :monotonic])`, padded so names sort in creation order), and a test that writes its own email takes it from `unique_email/1`.
- **A fixed catalogue is stored once, before the sandbox starts.** Rows every test grants or reads (core's permission catalogue, `Bootstrap.permissions/0`, roles, settings) are written by the test boot the way an install writes them, committed and outside any sandbox. A test then only reads them (`named_permission!/1`), and a test that counts rows counts its own. The boot takes the extra names a repo's suite grants as an option.
- **Size the pool to the async tests.** `pool_size: System.schedulers_online() * 2` in `config/test.exs` matches ExUnit's default `max_cases`, so no test waits in the pool's queue.

### Do slow work once

- **A module whose tests only read what one slow setup writes** installs it in `setup_all` on one module-wide sandbox connection (core's `module_sandbox/0`: `shared: true`, `ownership_timeout: :infinity`, rolled back after the last test). Such a module is sync, and its tests only read. Unload what the setup built at the end, so the node is as it was.
- **A fixture that does not change is decoded once per run.** Keep the decoded value in `:persistent_term`, one key per file (core's `Test.KitBundles`). Two tests asking at once both decode and store the same value.
- **A property creates its fixtures once**, in `setup` or `setup_all`, not in every generated run.
- **Work a test does not check is skipped by the test.** A test about policies compiles no CSS, a test about a failing download takes no retry backoff. Make the code's wait or step an option the test config sets (`retry_delay: 0` through an app-env option) and keep the production default.
- **A repeated pure check is remembered by the code.** When the same input is checked again and again (a form validating on every change, then once more on submit), keep the passing answers in an ETS table keyed on everything the outcome depends on: the input, the compiler options, and the MD5 of every module it used. A refusal is computed again each time, the table is bounded, and a telemetry event reports `:hit` or `:miss` (core's `CodeCheckMemo`). Test the miss paths: a changed dependency must not be a hit.
- **Ask the cheap question first.** Check policy (`Ash.can?`, no query) before validation that compiles or queries, so a refused caller pays for neither.
- **Write in bulk.** One `Ash.bulk_create` upsert beats seventy single upserts, each with its own read-back and notification.

### Time and waiting

- **No wall clock in an assertion.** Inject the clock or the limit as an option and assert on what the code decided.
- **A clock the test can move.** Code that measures time reads one clock function: the system clock unless the process holds another (a process-dictionary read, core's `RenderMetrics.put_clock/1`). The test installs a fake clock (core's `Test.FakeClock`), advances it by exact amounts, and asserts exact numbers. A LiveView runs in its own process, so it installs the clock in `mount/3`.
- **A cost claim is counted in reductions** (`Process.info(self(), :reductions)`, core's `Test.Work.reductions/1`): a lookup is tens of reductions and a scan thousands, on any machine. This replaces a wall-clock limit, and the test runs in every suite instead of behind a `:performance` exclude.
- **Keep `assert_receive_timeout` low, about 2 s** (`ExUnit.configure/1` in `test_helper.exs`). A passing wait costs nothing at any limit, a lost message fails after the limit, and 30 s makes every such failure a 30 s stall. A wait that really is long passes its own timeout, and the test's name says what it waits for.
- **Prove an async fix on a loaded machine:** `mix test <file> --repeat-until-failure 50` with the CPU busy (`yes > /dev/null` on every core).

### Shape and visibility

- **Properties for rules, examples for named edge cases.** A rule checked by many look-alike examples becomes one StreamData property (`ExUnitProperties`) plus the few cases that have a name.
- **See the slow tests.** On CI, add a formatter beside `ExUnit.CLIFormatter` that prints the 20 slowest modules and tests when the run ends (core's `Test.SlowestFormatter`, enabled by the `CI` variable). Do not use `--slowest` there: it turns on trace mode, which runs one module at a time and lifts every timeout. A module over about 3 s or a test over about 200 ms is a finding.

## Running

- While working, run only the tests of the files you changed.
- Run the full gate once at the end: the repo's CI alias (`mix ci` where it exists) and, for an Ash repo, a fresh `MIX_ENV=test mix ash.codegen setup && mix test`, then a few random seeds.
- Where GitHub Actions is off for a repo, this local gate is the check.
- Check background test runs for hangs, and use `/bin/rm`, `/bin/cp` and `/bin/ls`, because the shell aliases prompt and hang.

## The final check

When a task is done, a separate check tests it twice over:

- **as a developer:** the gate, reading the docs, probing edge cases;
- **as an end user:** in the admin UI through the browser, where there is UI.

Only then report it as ready.

## Waiting for a page that loads in the background

- Wait for a page with a settle helper, never with `render_async/2` itself or a fixed number of rounds. A page's reads come in chains (a gervaz component drawn inside a finished read starts its own; a broadcast the test caused is read after a message the page sends itself, `send_update/2` or `LivePage.soon/3`), and `render_async/2` waits only for the tasks running when it is called: once or twice passes on a quiet machine and fails on a busy one. The helper looks from inside the LiveView's process, between two of its messages (`:sys.replace_state/2` runs a function there that reads `Process.info(self(), :message_queue_len)` and the `live_async` tasks of the socket and every component at the same instant; read from the test's process the two race, as the page takes its next message the moment it answers): tasks running → `render_async/2`; messages waiting → look again (the look queues behind them); settled when neither, with a round cap that raises. A repo without one adds it to `test/support` before its first LiveView test.
- A change made through a second LiveView (another tab) is settled on that view first: its own work (a form save that comes back as a message, a history line it then writes) runs in its process, which settling the page that hears it does not wait for.
- A page never starts a read under a name that may still be running (`start_async/3` cancels it, and a task killed mid-query drops its database connection: a reconnect in production, the whole shared sandbox in a test, which then fails with `DBConnection.OwnershipError` "using mode :manual"). Start it with `LivePage.start_read/3`, which keeps the second ask and runs it once the first has answered.
- Prove a flaky fix with the CPU loaded (`yes > /dev/null` on every core) and `mix test --repeat-until-failure 40 <file>`: a race that needs a busy machine never shows on a quiet one.

## A payment stage is done when the real sandbox says so

A mock answers what its authors fixed: stripe-mock never returns a payment that was paid, refunded or pending, and it knows nothing of the account's own defaults (a sandbox that sells as merchant of record, which refused every checkout until products carried a tax category, a thing no mock test showed). Run the stage's truth test against the real sandbox once before calling it done, with the key only in the environment of the test command, and make it clean up what it made at the provider. The fast suite stubs only what the mock cannot answer, by path, from the SDK's own objects (`Support.StripeMock.stub!/1`).

## Proving a race

The sandbox gives every test one shared connection, so requests in a test take turns and a read-then-write bug passes. A rule that must hold under concurrency (a download count at its limit, a claim that only one caller wins) is proved in its own module that switches the repo to real connections (`Sandbox.mode(Repo, :auto)`), writes committed rows and deletes the site, which takes its rows with it, when it ends; it starts many `Task.async_stream` callers at the rule and asserts the exact number that got through. Break the rule once (leave the limit out of the update) and see the test fail, so it is known to catch something.

## Email in tests

The accounts a test makes get the core's confirmation email, so `assert_email_sent/0` finds the wrong one: keep the receipts apart (`Support.Store.sent_emails/0`, `flush_mail!/0`; mail runs inline in tests, so a drain waits for nothing). The function given to `assert_email_sent/1` must end in a truthy value: a `refute` ends in `nil`.
- **A seeded order is not a paid one.** `Ash.Seed` writes the order a payment would have made, so a gap in the path before it (no customer asked of the provider, no buyer email) cannot show; a test of the buyer's pages goes through the payment's webhook (`fulfilment_test.exs`), and a seed is used only to set the state of a page test.

## Browser runs sign in once

A browser run signs in once per role and saves the browser's storage state (Playwright `storageState`, `state-<role>.json`), and every later page and run loads it. Posting the sign-in form again and again trips the CMS sign-in limiter (`MishkaCmsCore.Runtime.States.RateLimitState`), and each refused try resets its window, so the run stalls for hours. If the limiter is hit on a test copy, restart that copy's server (the limiter lives in memory) instead of waiting.
