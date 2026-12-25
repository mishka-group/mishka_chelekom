# Decisions

An ADR here is one decision in one file, made from [adr-template.md](adr-template.md) with every heading filled.

- Files are numbered in order: `0001-slug.md`. Take the highest number and add one.
- Write one only when all three are true: it is hard to reverse, it surprises a reader without its context, and there was
  a real choice.
- A decision that changes gets a new ADR; the old one says which one replaced it.
- **Look both ways before a commit**: does this change need an ADR, and does it make an old one untrue? Search `docs/adr/` for
  what you change. When the decision changed, write a new ADR; when only a fact in it is wrong, correct it there and say what was
  wrong.
- It gets its line here in the same commit; `test/mishka_chelekom/agent_files_test.exs` fails on one that is missing,
  on a number used twice and on a missing heading.

| Number | Decision | Status |
|---|---|---|
