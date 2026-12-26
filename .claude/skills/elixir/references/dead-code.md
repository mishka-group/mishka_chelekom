# Dead code

1. Define the liveness roots for the scope. Include public and external entry
   points, application supervision, configured modules, and framework
   registrations. Inspect references across umbrella apps where applicable.
2. Use the project's analyzer or supported xref commands with source inspection.
   Trace reachability from the roots. A group of modules can call each other
   and still be unreachable. Tests show what they exercise, but tests alone
   do not establish production use.
3. Before marking a candidate dead, check macros, generated modules, behaviours,
   protocols, dynamic calls, configuration, and external consumers. Treat
   unresolved candidates as investigations. A reference search alone does not
   prove a published API is unused.
4. For an authorized fix, remove one confirmed candidate or cluster at a time.
   Check compile warnings, behavior tests, and public entry points affected by
   the removal. Report candidates that need more evidence.

Use an Elixir script when repeatable graph analysis warrants it. Prefer an
existing project tool. An analyzer should accept a scoped Mix root, report
its liveness assumptions, and produce evidence for review without deleting files.
