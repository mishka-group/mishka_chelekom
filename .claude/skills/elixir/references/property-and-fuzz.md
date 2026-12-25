# Property and fuzz tests

1. Name the contract and a useful invariant. Examples include a round trip,
   idempotence, valid output after a state transition, or a bound on the work
   a function can perform. Use the project's existing property-test tooling,
   such as StreamData when it is configured.
2. Generate inputs that exercise meaningful cases, including boundary values.
   Compare with an independent expected result where practical. For
   stateful code, generate valid command sequences and check the state and
   effects after each transition.
3. For fuzzing, select the input boundary and the failure it must handle.
   Include malformed or truncated input and unexpected values. Specify the
   allowed rejection results. Bound the input size, test count, and runtime.
   Isolate crashes and effects when the test needs a separate process.
4. Record a reproducible seed, minimized case, or failing corpus input.
   Preserve a confirmed defect as a deterministic regression test. Report
   the limits of the run and use the project's tooling and dependency rules.

## Verify the run

- Compare required test families with those selected and completed. Check
  paths and tags. A focused run can bypass checks for missing families.
- Before another run overwrites a report, check its completion status, run
  ID and source digest against the run and working tree. Mark stale,
  incomplete or unverified results unknown.
- Report actual counts for generated cases, fixed examples and corpus
  replays separately. Record the seed, input size, time and shrink limits.
  Distinguish configured budgets from measured work.
- Replay the minimized input against the same source. Confirm the same
  failure and check the regression after the fix. If shrinking stops at
  a limit, report the smallest confirmed case and the limit.

## Choose a test

- For server-sent events (SSE), split a fixed byte stream at generated
  positions, including inside UTF-8 characters and between CR and LF.
  Compare normalized events and final state with a known result and
  single-chunk decoding. Truncate provider output. Check the specified
  error or partial result and exclude false completion.
- For OTP, generate commands, crashes, restarts and replay. Compare state
  and visible effects with a small independent model after each step.
  Wait for observable recovery. Check for lost or duplicate effects.

Use [StreamData](https://stream-data.hexdocs.pm/) for generators and
shrinking or [PropCheck](https://propcheck.hexdocs.pm/api-reference.html)
for state machines when they fit the project. Shrink failing sequences
while preserving preconditions. Save the smallest reproducer and seed.
Keep pull request runs short. Give extended runs explicit time and size limits.

[Hegel for Elixir](https://hegel-elixir.hexdocs.pm/readme.html) uses a
Hypothesis-derived engine. Treat the beta as a trial. Check native library
support and reproducibility before adoption. HypoFuzz targets Python
Hypothesis tests. Antithesis tests running systems. Assess their setup,
isolation and cost separately.
