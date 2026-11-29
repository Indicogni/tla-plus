---
id: 09-03-ex1
tier: warm-up
minutes: 5
lesson: 09-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-03-ex1 · Not an invariant

**Tier:** warm-up. **Time:** about 5 minutes.

A pop-up toaster with a safety property, `NoHeatWhenUp`, and a liveness property, `ToastPops`. A teammate put all three checks in one cfg.

1. Run `./tla check 09-03-ex1`. `Toaster.cfg` stops with a TLC error. Read it: what does TLC say `ToastPops` is not?
2. Open `Toaster.live.cfg`. Which keyword does it use for `ToastPops`?
3. Fix gap g1 in `Toaster.cfg`, so that the safety cfg holds only what an invariant can be.
4. Run the check again. Both cfgs should pass, with every action firing and the witness reached.

Then answer for yourself: if TLC had accepted `INVARIANT ToastPops`, what would it have had to check in each state, and why can no single state answer that?

`Toaster.cfg` must meet its goal, "goal met: pass". `Toaster.live.cfg` has no gap and keeps passing. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Hints: `HINTS.md`, under "09-03-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/09-eventually/exercises/03-ex1-not-an-invariant/`; open it after you have a passing answer of your own.

Done when: `./tla check 09-03-ex1` prints "goal met: pass".
