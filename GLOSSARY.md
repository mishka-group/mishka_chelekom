# Glossary

One word for one thing.

| Word | Meaning |
|---|---|
| Project | the app that uses this library; the CMS is one of many |
| Component | a template and its options; in a project it is that project's own module |
| Styled, Headless | a component with its looks; one with behaviour and parts and no looks |
| Mob component | a native one, made in `development/mob` for an app on a phone |
| Catalog | the `.exs` beside a template: its options, what it needs, its docs facts |
| Generate | to write a component into a project with a mix task |
| Prefix | what a project puts before our component or module names |
| Preset | a named set of components that are generated together |
| Kit | a project's own variants, colours and sizes over the components (`MishkaChelekom.Kit`) |
| Override | a project's module in the place of a component (`MishkaChelekom.Overrides`) |
| CMS bundle | a whole set of components as one JSON file, which the CMS installs; also called a UI kit there |
| Engine | a script in `priv/assets/js` that a hook drives |
| Rehearsal | a run of `release.yml` with no version: every check of a release, and nothing published |
| Native barrier | the wait of a device test until the app has drawn the newest screen |
