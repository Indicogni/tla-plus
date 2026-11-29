<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-review · Answer

**The flaw.** `Scoop` is defined but missing from `Next`, so nobody can ever take ice out of the bin. Once the bin is full and a tray of ice is waiting, the ice maker is stuck for good. TLC reported exactly that as a deadlock, and `CHECK_DEADLOCK FALSE` hid it.

**How TLC shows it.** `IceMaker.fixed.cfg`, which keeps deadlock checking on, reports a deadlock: the trace fills the bin and ends with a frozen tray and nowhere to put it. The teammate's claim "every action in `Next` fires" was true, and that was the trap: coverage checks the actions in `Next`, and `Scoop` was not one of them. A stuck state is a design only when nothing should ever happen next. Here something should (someone takes ice), and the spec cannot express it.

**The fix.** Add `\/ Scoop` to `Next`, and delete `CHECK_DEADLOCK FALSE` and its comment from the teammate's cfg, as the solution's `IceMaker.cfg` does. Both cfgs then pass with all four actions firing and `BinFull` reached. A fix that leaves `Scoop` out and adds something else to `Next` instead, such as a step that changes nothing or one that throws the ice away, also ends the deadlock. It does not pass: `IceMaker.fixed.cfg` names the four actions in its `@coverage` line, and `./tla` reports that `Scoop` is not an action of `Next`.

**A review comment.**

> `Scoop` is defined but not listed in `Next`, so the model can never take ice out of the bin; the deadlock TLC reported is the bin full forever, not the machine waiting. I found it by running the cfg with deadlock checking on and reading the trace, then noticing that coverage only counts actions in `Next`. Please add `Scoop` to `Next` and drop `CHECK_DEADLOCK FALSE`; with that change TLC finds no deadlock and every action, including `Scoop`, fires.
