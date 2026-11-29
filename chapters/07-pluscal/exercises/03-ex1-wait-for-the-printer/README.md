---
id: 07-03-ex1
tier: warm-up
minutes: 5
lesson: 07-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07-03-ex1 · Wait for the printer

**Tier:** warm-up. **Time:** about 5 minutes.

Two warehouse packers share one label printer. A packer claims it by writing its own name into `holder`, prints, and releases it. In `LabelPrinter.tla`, the claim waits for nothing: its `await` says `TRUE`.

1. Run `./tla check 07-03-ex1` and read the trace: how do both packers end up printing?
2. Fill gap g1: replace the `TRUE` so that a packer may claim the printer only while nobody holds it. Delete the `\* GAP` marker.
3. Run the check again. Then read the translation of `Claim`: where did your condition go?

Before you run it: once one packer holds the printer, what can the other packer do?

Hints: `HINTS.md`, under "07-03-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/07-pluscal/exercises/03-ex1-wait-for-the-printer/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or the witness `BothFinished` is not reached, `./tla` prints "goal not met" and exits with code 1. A condition that is never true makes the packers wait for ever, and TLC reports a deadlock.

Done when: `./tla check 07-03-ex1` prints "goal met: pass".
