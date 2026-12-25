# Reviewing a change to Mishka Chelekom

For a person or an agent who reviews. The rules a change follows are in [AGENTS.md](../AGENTS.md).

## Important

Report these first, and hold the change for them:

- **A caller breaks with no warning**: a public function, an option, a DSL word, an error or a generated file that changed
  shape and has no line in `CHANGELOG.md`.
- **An input from outside is trusted**: an atom made from it, a path, a template or HTML built from it, a size with no limit.
- **A failure is taken for a yes**: a check that answers `:ok` when it could not run.
- **A secret or personal data is written down**: in a log, an error, telemetry, or the state of a process, which a crash logs whole.
- **It works only in the CMS**: a name of the CMS, a site or an extension in the code; an optional dependency used where it may be missing.
- **A project's own code is lost**: a generator that writes over an edited file, or a second run that changes something.
- **A generated file does not compile**: with a module or component prefix, with a part of the options, on the oldest Elixir we support.
- **A component runs what a visitor typed**: `raw/1` on a value, a URL from outside with no check, an inline `<style>` or `<script>` that a
  page's security policy blocks.
- **A component cannot be used without a mouse**: a lost focus, a role or a name that is missing, a key that does nothing.
- **A class that draws nothing**: a Tailwind v3 name, a colour the theme has not, two classes that fight.
- **`priv/mob` edited by hand**, or a mobile component changed with no `mix mishka.mob.sync`.
- **What `mix mishka.ui.add` fetches is trusted**: a name, a path or a file of another's component that no check of its shape saw.

## How

- Each finding names the file and line, the input that breaks it, and what the caller then sees; a rule of
  `AGENTS.md` or of the `mishka-code-design` skill is named by its number or heading.
- A claim you could not confirm is a question.
- Skip: generated files, copied skills in `.claude/skills/`, what `mix ci` checks, `mix.lock` and `dependency-rules.md`.
- At most five remarks on style, after everything else.
- Nothing important found is a good review: say what you checked.
