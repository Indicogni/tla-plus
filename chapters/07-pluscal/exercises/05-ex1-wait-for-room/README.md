---
id: 07-05-ex1
tier: warm-up
minutes: 5
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07-05-ex1 · Wait for room

**Tier:** warm-up. **Time:** about 5 minutes.

An oven bakes `Loaves = 3` numbered loaves onto a cooling tray with `Slots = 2` places, and a shop assistant sells them, oldest first. In `BakeryTray.tla`, the oven's `await` says `TRUE`.

1. Run `./tla check 07-05-ex1` and read the trace: how many loaves are on the tray in its last state?
2. Fill gap g1: the oven may put a loaf on the tray only while the tray has a free place. Delete the `\* GAP` marker.
3. Run the check again.

The witness `TrayFull` must be reached: a condition that keeps the tray from ever filling up is too strict, and `./tla` says so.

Hints: `HINTS.md`, under "07-05-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/07-pluscal/exercises/05-ex1-wait-for-room/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 07-05-ex1` prints "goal met: pass".
