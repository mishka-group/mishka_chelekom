---
name: setup
description: "Check, install, configure, or refresh optional Usage Rules for the current Mix project."
---

# Set up project guidance

Usage Rules can bring package-maintained guidance into a file that the
project's coding agent reads. Explain the tool when the user asks to set up
project guidance or when the task calls for it. Normal Elixir work can use
the installed package source and versioned docs directly.

## Understand

1. Identify the Mix project or the intended umbrella root. Check its Elixir
   and OTP constraints, installed toolchain, `mix.exs`, `mix.lock`, project
   instructions, and current Usage Rules config. Identify the host's
   supported project instruction file. Inspect dependency rule files when
   they are available.
2. Check the docs and dependencies for the version already in use or the
   version that fits the project's supported toolchain. Inspect
   `mix help usage_rules.sync` in a disposable copy when loading the task
   would run project code or write build output. Current releases use
   `:usage_rules` in the Mix project config. Use the target version's
   documented form and available options.
   [Upstream guide](https://usage-rules.hexdocs.pm/readme.html)
3. For an inspection or read-only request, return the status, proposed
   file changes, required access, and an example of the resulting guidance.
   If the project, runtime, host, or dependency access cannot support the
   setup, explain the constraint. Use the package's local rules or versioned
   docs for the current task. If there is no Mix project, explain how to
   identify or create one before applying this method.

## Configure or refresh

1. Reuse compatible config, its destination, and its selected rules. For
   new config, select the project's supported instruction file and a small
   set of relevant rules. Prefer links for long rules when the target host
   can resolve them. Use built-in Elixir or OTP guidance when it fits.
   Add skill generation only when the user requests it.
2. If the package is missing, explain each new development dependency and
   install only within an explicit grant. Follow the compatible version's
   instructions. Reuse Igniter when the project uses it and the selected
   version supports its installer. Otherwise use the documented dependency
   and configuration path. Inspect the proposed lockfile change and
   preserve unrelated dependency selections.
3. Preview the intended sync by running it in a disposable copy. Use the
   same dependency versions, config, and existing managed files. Inspect
   project commands, dependency config, and all managed output paths before
   running it. Compare the resulting files with the starting files, including
   removed managed entries or files. In the 1.3.1 pilot, native dry-run
   omitted a removal that actual sync applied. Use the copy's file diff
   to approve the output. Stop the apply step if output would leave the
   intended project or change unrelated content.
4. When the request permits the resulting changes, apply only that
   configuration and sync. Preserve existing handwritten instructions.
   Apply the reviewed proposal to the same source state. If relevant files
   change after preview, review the new diff before applying.

## Verify

Check the final diff and verify that the host's instruction file can lead
the agent to the selected rules. Check links in the intended checkout.
In a disposable copy, run sync again with the final config and output.
Confirm that it leaves the files unchanged. For a partial failure, restore
only this attempt's changes and report any files that need reconciliation.
Preserve concurrent edits.

Return the tool version, output path, rule sources, and what changed. Show
one useful rule and when it applies. Explain that refreshing after a
dependency change uses the project's existing sync command.
[Sync task](https://usage-rules.hexdocs.pm/Mix.Tasks.UsageRules.Sync.html)
