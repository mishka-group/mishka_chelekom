# Insider on a dev node

`insider-lab` (Hex `insider_lab`, MIT) attaches to a running BEAM node over distribution and loads
its observer with `--load`: the host gets no dependency. Checked on Mishka CMS with insider 0.1.5,
Elixir 1.20.5, OTP 29.

The commands below name the CMS host, where they were tried. Here the node to watch is `development/web` (port 4002, no
database, no Mnesia, so step 1 and `DB_NAME` fall away). The native app has its own way in: [mob.md](mob.md).

## Set up once

1. `mix escript.install hex insider_lab`. Add the folder Mix prints to `PATH`; under asdf it is
   `~/.asdf/installs/elixir/<version>/.mix/escripts`. When Hex times out, use an empty `HEX_HOME`.
2. `(umask 077 && openssl rand -hex 24 > ~/.mishka_cms.cookie)`.

## Use

Run it in your own clone, on your own port and database, never on the owner's 4040.

1. Delete the clone's `.mnesia/dev` first: `mix dev_reset` and the seeds run as an unnamed node, and
   Mishka Installer's Mnesia schema is bound to the node's name (a named start then fails with
   "node mismatch … different schema dir"). Delete it again whenever the node name changes.
2. Start the node with the host part `localhost` (a machine hostname makes every call slow, then
   `connect_timeout` or `target_not_found`):
   `PORT=<port> DB_NAME=<db> elixir --sname mishka_cms_<you>@localhost --cookie "$(cat ~/.mishka_cms.cookie)" -S mix phx.server`
3. Watch:
   ```bash
   N=(--node mishka_cms_<you>@localhost --cookie-file ~/.mishka_cms.cookie)
   insider-lab live capabilities "${N[@]}" --load
   insider-lab live start "${N[@]}" --component logger --component telemetry --component poller \
     --telemetry-event-min-duration mishka_cms.repo.query=0 --lease-ms 300000
   insider-lab live mark "${N[@]}" --session <id> --label before
   # reproduce the problem
   insider-lab live digest "${N[@]}" --session <id> --since-mark --human
   insider-lab live events "${N[@]}" --session <id> --since-mark --format compact
   insider-lab live stop "${N[@]}" --session <id>
   ```

## What it shows

- Request time split into the wait before Phoenix (in dev: the code reloader) and the time inside it.
- Error signatures per request, repo query timings (the default hides queries under 100 ms: keep
  `repo.query=0`), and every 5 s the top processes, ETS tables, ports and VM samples.
- `insider-lab live process "${N[@]}" --name <registered name>` for one process's state and mailbox.
- Oban events only with `--exclude-origin none`; LiveView events only once their telemetry names
  are added (`discover` lists them).

It records; it does not click. A signed-in page needs you to drive the traffic. It does not see the
browser, the database's rows, or OpenTelemetry without an SDK. The rich profile prints payloads, so
the dev database holds no real personal data.
