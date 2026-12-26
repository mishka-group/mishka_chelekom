---
name: debug
description: "Find the supported cause of an Elixir failure and, when asked, repair it with a focused check."
---

# Debug an Elixir failure

1. Capture the failing command, input, and error. Inspect the test or caller,
   then use the smallest existing check that reproduces the failure. For a
   stack trace, point to the first relevant frame in the project's code and
   explain what led there.
2. Compare the observed behavior with the caller's expected result. Trace
   the input, pattern match, return value, or process event that produced the
   failure. If the reproduction depends on missing services or data, give the
   evidence available and name what would confirm the cause.
3. If the user requests a fix, use the [change guide](../../write.md). Add
   a focused regression test when the existing check does not cover the
   behavior. Repeat the failing check and run related checks as necessary.

Return the cause, evidence, and repair or proposed action. Explain a term
such as pattern match or exception when it helps the developer understand
the failure.
