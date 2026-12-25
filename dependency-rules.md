# Usage rules of the dependencies

`mix usage_rules.sync --yes` writes them below, between its markers, as links that start at the root; never edit those
lines by hand. What is written by hand stands above them.

The task comes from the `usage_rules` package. It is a dependency of the test env
alone here, for the test of our own rules, and `mix.exs` has no list for it, so nothing is synced yet: until `TODO.md` loses its line, read a
library's rules in `deps/<package>/usage-rules.md`.

<!-- usage-rules-start -->
<!-- usage-rules-end -->
