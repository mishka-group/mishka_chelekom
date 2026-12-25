# Performance

1. **Measure first.** Name the number that is too slow and how it is measured. Fix the biggest cause, and keep a change only when
   the number is clearly better and every test passes. The PR has both numbers.
2. **Count the queries a change adds.** A list page costs the same number for ten rows and for a thousand. Load what a row needs with
   the list, never one row at a time.
3. **Bound what is read.** Every read that can grow has a limit or a page. A sum over many rows is worked out in the database.
4. **A process many callers ask is a queue**: [processes.md](processes.md).
5. **Slow work leaves the request.** A call to the outside, a file or a mail is a job; the person sees that it is under way.
6. **A cache comes last**, after the query is right, and with it the line that says what clears it.

## Before you trust a number

- **Say first which result would change your decision.** Then run each side at least five times, in turns, and give the median and
  the range. A gap smaller than the range is no difference.
- **Name what limits it**: the query, one process, the CPU, the network. Without that you do not know what you measured.
- **Did the work happen?** Count errors and look at the result. A refusal, a cache hit or a stream nobody reads is fast too.
- **A check fails loudly when its setup did not happen**: a build that failed, a server still on the old code, no rows. A check that
  passes then is worse than none. A result better than it can be is a fault in the check until you know why.
- **Is it like production?** The same data size, the pool, a compiled release or `MIX_ENV=prod`, no code reloader.
- **Does it matter to a person?** Give the whole request beside the part: a part that is 1% of it can win 1%.

Not when: code that runs once a day on few rows. There the plain version stays.
