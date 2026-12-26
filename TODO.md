# Known gaps

A gap (something that cannot be done yet, or a proposed decision the code does not follow) has a line here. Delete the
line and every mention of the gap in the commit that fixes it.

- [ ] What iOS draws otherwise than Android, in Mob itself: `development/mob/IOS_TODO.md`.
- [ ] The device suite sometimes hangs for 30 s on CI, in `MishkaMob.Device.native_barrier/1` after typing: a few tests in a row
  time out, then it goes on. Seen with Mob 0.9.45 in two release runs, and once on a local emulator with `v0.0.11-alpha.4` (Mob 0.9.27), so it is older than 0.9.45; cause not known.
