# recon: ask a running node one question

`recon` (Hex, BSD-3-Clause, by Fred Hebert) looks inside a running BEAM without hurting it: which process is stuck, who holds the
memory, and which calls really arrive with which arguments. Use it instead of guessing or adding `IO.inspect`. It is no
dependency here yet (`TODO.md`): for one session, in your own clone, add `{:recon, "~> 2.5", only: [:dev, :test], runtime: false}` to
`mix.exs`, run `mix deps.get`, and take both changes out again. Every call here was run with recon 2.5.6 on Elixir 1.19.5, OTP 28.

| You want | Take |
|---|---|
| to record a node while you reproduce something, and read what happened | [insider.md](insider.md) |
| one answer now, or to see the calls of one function | recon |
| to see a wrong value inside a test | `dbg/1`, taken out again |

## Get a shell on the node

- Your own app: start it as `iex --sname <name>@localhost -S mix phx.server`, in your own clone, port and database.
- A node that runs already: `iex --sname me@localhost --cookie "$(cat <cookie file>)" --remsh <name>@localhost`. How a dev node
  gets its name and cookie: [insider.md](insider.md).
- **A generated component runs in the node of the project it was generated into**, and that project does not take the dev dependencies of a package. When
  `:recon` is not there, start IEx in this repo with `iex --sname lab@localhost --cookie … -S mix run --no-start` and hand it over.
  Nothing is written to the other project, and it is gone at the next start:

  ```elixir
  Node.connect(:mishka_cms_dev@localhost)
  :recon.remote_load([:mishka_cms_dev@localhost], [:recon, :recon_lib, :recon_trace, :recon_map, :recon_rec])
  ```

## By symptom

| Symptom | Ask | Read |
|---|---|---|
| a page or a call hangs | `:recon.proc_count(:message_queue_len, 5)` | a queue that is not near 0 is the process all wait for |
| what is that process doing | `:recon.info(pid_or_name, :location)` | `current_stacktrace`: the line it stands on |
| who does it wait for, who waits for it | `:recon.info(pid_or_name, :signals)` | links and monitors |
| the CPU is busy | `:recon.proc_window(:reductions, 5, 1000)` | the most work in that second; `proc_count` shows old age instead |
| memory grows | `:recon.proc_count(:memory, 5)`, then `:recon.proc_count(:binary_memory, 5)` | one big process, or binaries it holds |
| memory grows, no process is big | `:recon.bin_leak(5)` | a large negative number: that process kept binaries it no longer needs |
| the node as a whole | `:recon.node_stats_list(3, 1000)` | process count, run queue, memory by kind, over time |
| a process has the wrong state | `:recon.get_state(name)` | it waits in the same queue, so not for one that is stuck |

`proc_count` answers `{pid, value, [name, current_function, initial_call]}`. A pid from a log goes in as `~c"<0.265.0>"`.

## See the calls of a function

Always with a limit, which is the last call it prints. `:recon_trace.clear()` ends it.

```elixir
:recon_trace.calls({MyApp.Prices, :total, :_}, 5)
:recon_trace.calls({MyApp.Prices, :total, :return_trace}, 10)
:recon_trace.calls({MyApp.Prices, :round_up, 1}, 5, scope: :local)
:recon_trace.calls({MyApp.Prices, :total, :_}, {10, 1000}, args: :arity)
:recon_trace.calls({MyApp.Prices, :total, [{[:"$1"], [{:>, :"$1", 10}], [{:return_trace}]}]}, 5)
:recon_trace.calls({MyApp.Server, :handle_info, :_}, 5, pid: MyApp.Server)
```

In order: each call with its arguments; with its answer too; a private function; ten a second, without arguments; only when the
argument is above 10; only in one process.

The answer is **the number of functions that match**. `0` means a wrong name or arity, or a module not loaded yet, and not
"it was never called".

## Traps

- **An Elixir `fn` as a pattern is refused** (`:shell_funs_only`), though the docs of recon show one: that is for the Erlang shell.
  Use `:return_trace` or a match specification, as above.
- **A function called inside its own module is not seen** without `scope: :local`.
- **Trace from a shell on the node**, never through `:rpc.call/4`: the tracer ends with the process that started it, and prints
  nothing.
- **A trace and `get_state/1` print everything**, tokens and people's data included. Use `args: :arity` where a secret goes by,
  and paste no output into an issue or a log.
- **`bin_leak/1` collects the garbage of every process.** Look at it once, not in a loop.
- A trace of a broad pattern (`{Enum, :_, :_}`) with a high limit can stop the node. Start with 5.
- Never on production without the owner's word.

## From an answer to a fix

What recon shows is a cause to prove, not the proof. Write the test that goes red for it (the `diagnosing-bugs` skill), and when
others will ask the same question again, add a telemetry event at that place ([telemetry.md](../principles/telemetry.md)). No
call of recon stays in `lib/` or in a test.

Docs: <https://ferd.github.io/recon/>. The book by its author, on finding faults in a live node: <https://www.erlang-in-anger.com>.
