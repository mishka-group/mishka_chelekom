---
name: understand-project
description: "Explain a Mix project or a named code path with source evidence and a useful first check."
---

# Understand a project

1. Locate the applicable `mix.exs`. If the repository contains several apps,
   identify the app or umbrella root that serves the request. Read the
   project instructions, version files, and existing check commands.
2. For a first tour, show the project entry point, a representative module
   under `lib/`, and the relevant test under `test/`. Explain Mix as the tool
   the project uses to build and run tests. For a named flow, trace one
   normal caller through the functions that return the result. Explain one
   Elixir concept that helps the user follow that code.
3. Give one next check and explain what it can prove. For a project with
   test setup that needs external services, find a smaller safe check or
   give the command without running it. Use an isolated copy if a read-only
   check needs to run project code.

Return a short map or trace with file references. State any point where
source inspection or the check could not confirm the behavior. If there
is no Mix project, describe the code that is present and explain the
smallest next step that fits the request.
