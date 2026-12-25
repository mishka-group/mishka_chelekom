---
name: blast-radius
description: Find what a change breaks outside its own diff, and prove by running code that it does not. Use before you land a change others lean on (a public function, an event or its payload, a DSL, a resource field, a permission name, a UI kit block, a setting), any change to a repo other repos depend on, or when somebody asks what a change could break.
---

# Blast radius

A list of callers is the easy part. The job is the breakage a search does not show, and **proof** that it is not there.

## 1. Say what changes for the others

Read the whole diff. Write one line for each thing somebody outside it can notice: a name, an argument, an answer, an error, an
order, a default, a time. Done when every hunk has its line or is marked "inside only".

## 2. Find who leans on it

Which repos depend on this one: `docs/STRUCTURE.md`, "Who depends on whom". Search each of them, then look where a search for the
module name finds nothing:

| Kept as | For example |
|---|---|
| a string or an atom | event names and payload keys, permission names, PubSub topics, telemetry names, `extra` of a hook |
| a row of a site | runtime pages and components that name a block and its attributes, settings, translations by their English text, page parts by key |
| a row of a job | the arguments of jobs queued before the deploy, and the module name of their worker |
| generated code | what a DSL, a `use` or a macro writes into other modules, gervaz templates and adapters |
| a file built earlier | UI kit JSON, migrations and snapshots |
| something outside | API clients, webhooks, links in emails already sent |

A site that is there keeps its old rows: ask what an **old** page, job or setting does with the new code.

## 3. Name the one fact that makes it safe

Most changes are safe because of one fact, such as "no stored page passes this attribute" or "the old payload keys are all still
sent". Write it in one sentence. Without such a sentence the change is not understood yet: go back to step 2.

## 4. Prove it by a run

A sentence that sounds right proves nothing, and neither does a line you can point at. Take the cheapest one that fails when you
are wrong:

- a test with the old row, payload or call against the new code;
- the suite of a repo that depends on this one, run against your change: `mishka_dep/2` takes a sibling checkout;
- the app itself, with the `verify` skill.

See it red once: break the fact on purpose, or run it on the code before the fix.

## 5. Report

- **The fact**, and the command with its output that proves it, or the word **unproven**.
- **Breaks**: how, where (`path:line`), and what to do about it.
- **Checked and fine**: which repos and which rows of the table, one line each.

A break in another repo is not fixed in passing. It goes to the owner, or into that repo's own PR.
