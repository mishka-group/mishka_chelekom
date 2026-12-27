# Mob: the native app

[Mob](https://github.com/GenericJam/mob) runs Elixir on the phone and draws native widgets. Mob ships its own rules. This page says
where our app is, which of Mob's pages to open, and what we learned beside them.

## The app

`development/mob` is a real Mob app, `:mishka_mob`. The native components are made in it, tested on a device and shown in a gallery.
It draws no HTML at all.

| Path | Holds |
|---|---|
| `development/mob/lib/mishka_mob/components/` | the components: the only place to change one |
| `development/mob/lib/mishka_mob/showcase/` | a gallery page for each, with examples and its table of props |
| `development/mob/android/` | the Android project and its bridge, `MobBridge.kt`, which is the app's own and can be fixed here |
| `development/mob/test/mishka_mob/` | tests with no device |
| `development/mob/test/device/`, `development/mob/test/e2e.exs` | tests on a device, and what runs them |

Its own pages, which hold there:
[CLAUDE.md](../../development/mob/CLAUDE.md) (its rules and its gate),
[README.md](../../development/mob/README.md) (what to install, the loop),
[test/device/README.md](../../development/mob/test/device/README.md) (how a device test is written),
[TAG_WHITELIST.md](../../development/mob/TAG_WHITELIST.md) (why a new tag must be named to `~MOB`) and
[IOS_TODO.md](../../development/mob/IOS_TODO.md) (what Mob's iOS side draws wrong, which cannot be fixed here).

### Work on it

Run these in `development/mob`, with the Elixir, OTP, Java and Zig of its `.tool-versions`:

```bash
mix deps.get
mix mob.doctor           # first, and whenever a build behaves oddly
mix test                 # no device
mix android.native       # build and install the app with its BEAM release
mix e2e                  # the device suite, on every attached device
mix e2e popover          # one file; --device <serial> for one device
mix precommit            # its gate, before you say it is done
```

- `mob.exs` and `android/local.properties` belong to one machine and are in no commit.
- `mix e2e` builds the app again only when something native changed, and else loads the changed modules into the running one. Nothing else drives
  the device meanwhile.
- **Never** `mix mob.push --all` with the suite: it writes over the device's `mob_nif.beam`. Never `./gradlew connectedDebugAndroidTest` or the
  Run button of Android Studio: they install the app anew, and the BEAM release on the device is gone.

### From the app to the package

`priv/mob` is made from the app. **It is never edited by hand.**

1. Change the component in `development/mob/lib/mishka_mob/components/`.
2. In the root of the repo: `mix mishka.mob.sync` (`--only <name>` for one). It writes `priv/mob/<name>.eex`, its `.exs` and
   `priv/mob/kit/`.
3. One thing in a new `.exs` is yours: the four `docs:` facts, which the task writes as `false` and keeps once you set them.
4. `development/mob/test/mishka_mob/generated_components_test.exs` fails when step 2 was forgotten.

A project gets a component with `mix mishka.ui.gen.mob <name>`; its rules for callers are in `usage-rules/mob/`. **A fix of a component is
done with the seven things of the skill** [mob-component-fix](../../.claude/skills/mob-component-fix/SKILL.md).

## Read first

The files come with the dependency, once `mix deps.get` ran in the app; the same pages are on <https://hexdocs.pm/mob>.

| Before you | Read in `development/mob/deps/mob/` |
|---|---|
| write any screen or component | `usage-rules.md` |
| come from LiveView | `guides/coming_from_liveview.md` |
| place or style something | `guides/components.md`, `guides/styling.md`, `guides/theming.md` |
| answer a tap, or start slow work | `guides/events.md`, `guides/screen_lifecycle.md` |
| move between screens | `guides/navigation.md` |
| use the camera, a permission, a notification | `guides/device_capabilities.md`, `guides/permissions.md`, `guides/push_notifications.md` |
| write native code | `guides/upstream_first.md`, `guides/plugins.md`, `guides/native_extensions.md` |
| write a test, or drive the app on a device | `guides/testing.md`, `guides/agentic_coding.md` |
| rely on something of one platform | `guides/mobile_surface_matrix.md`: what works on which; `guides/support_matrix.md`: the oldest system it runs on |
| meet a build or a start that fails | `guides/troubleshooting.md`; `mix mob.doctor` first |

## The rules that are forgotten

- A tap arrives in `handle_info/2`. Keep a last clause that takes what no other did: without it an unknown message
  crashes the screen, which starts again from `mount/3` with its state lost.
- `mount/3` answers at once: slow work goes through `Mob.Socket.start_async/3`, and its result arrives in `handle_async/3`.
- A long list is a `<LazyList>`, and what repeats has an `:id` that stays the same.
- A control with no text has an `:id`. Our device tests find everything by it, and only a node with one has a frame to measure.
- Native code goes into Mob or a Mob plugin, not into the app, unless only this app will ever need it. A component is plain Elixir, a
  `Mob.Composite`: a project that generates it gets no Kotlin or Swift of ours.
- Android and iOS lay things out by different code. A layout seen on one is not proven on the other: say which you saw.
- A web page's hooks, CSS classes and `phx-` attributes do not exist in a native screen. (Mob can also show a LiveView in a
  `<WebView>`; our app does not.) What the two share is plain Elixir.

## A device test that fails in CI

An error CI shows and your own emulator shows once is the same error until the log says otherwise. "My computer is slow" is a guess: find
what the app waited for.

| What you see | Look at | What it was |
|---|---|---|
| tests that type time out | `adb shell dumpsys window \| grep mCurrentFocus`, and `ImeTracker` lines in logcat | another window has the focus, such as a "System UI isn't responding" dialog, so Android refuses the keyboard and what waits for it waits its whole timeout |
| the app does not answer, in a different test each run | `Skipped N frames` in logcat (60 is a second) | a page held the main thread longer than one call waits; ask again within a bound |
| a missing element, always the same one | the ids and data the page draws now | a renamed id that the test still names |

- **Make your emulator like CI's** before you say it cannot be reproduced. One that reports a hardware keyboard raises no soft one:
  `adb shell settings put secure show_ime_with_hard_keyboard 1`. CI hides system dialogs: `adb shell settings put global hide_error_dialogs 1`.
- **Red first**: get the failure of CI, at the same line, on the code without the fix. Then the same steps with the fix.
- Our own waits are `MobBridge.awaitNextFrame` (the app) and `sync/0` of `MishkaMob.Device` (the test). `mix e2e tooltip` after
  `adb shell am force-stop com.example.mishka_mob` starts on a cold app.
- **CI runs this suite only in a release.** On a PR the `android-e2e` jobs are green with every step skipped. After a change under
  `development/mob`, `priv/mob` or `.github/scripts/android_e2e.sh`, rehearse on the branch:
  [mishka-release](../../.claude/skills/mishka-release/SKILL.md), "Rehearse the tag".
- When the cause is not clear, log what the wait is stuck on, for one run, and take the line out again.

## Prove it

1. A unit test in `development/mob/test/mishka_mob/`: no device, for what a component or a screen answers (`Mob.ScreenCase` mounts a screen).
2. The running app, through `mix e2e` and the helpers of `MishkaMob.Device`: the tree says what the screen asked for, the frames say where
   it was drawn. Only the frames, or a picture, show a control squeezed to nothing.
3. A real device for size, touch, permission and speed. In the report say which of the three you reached.
