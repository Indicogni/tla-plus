<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP4 twin · The dock scanners

**Tier:** twin, timed. **Time:** two hours, from a blank page. Graded by `./tla check --checkpoint 4 --twin`. No AI for this one: write the spec, the properties and the mapping yourself.

## The requirement

Workers at a loading dock each scan one received pallet with a handheld scanner. The scanner sends the report to the inventory server over a radio link that loses packets and delivers the survivors in any order. The scanner cannot see the radio: while it waits it may send the report again at any moment, as often as it likes. A running server takes a report off the air into its buffer. Later it commits the report to its ledger, and only then sends the scanner a beep. A beep that reaches a scanner still waiting turns it green, for good. Stray copies of a report or a beep may still be in the air afterwards. A report that arrives twice is booked twice, which changes nothing.

The server may crash, at most `MaxCrashes` times. A crash empties its buffer and leaves the ledger alone. A supervisor restarts it, with an empty buffer. The radio may lose any packet, as often as it likes, but it is never cut off for good: a packet sent again and again gets through sooner or later. Nothing forces it to lose anything, a worker to scan, or the server to crash. The scanner's retry timer, the server's loop that takes reports in and commits them, the scanner's receiver and the supervisor are machines: assume the least fairness about the system that makes the promise below hold, and no more.

The warehouse manager's sentences, which you write as `Safety` and `Liveness`: **no scanner turns green unless the pallet is in the ledger, and nothing reaches the server that a scanner did not send. Every pallet that is scanned is confirmed to its scanner sooner or later.**

And the dock handbook's sentence, which you turn into a mapping: **to the handbook, a pallet is scanned, then booked, then acknowledged.** `GateRef.tla` states that handbook, one step at a time, with its own `Liveness`. Read each pallet's state off the server's variables, so that every step of the system is a step of the handbook or a stutter.

## What you write

The skeleton gives you the constants, the variables, `Packets`, `vars`, `Next` and the witness `AllConfirmed`, and nothing else. You write `TypeOK`, `Init`, the eight actions and `Spec` in `Scanner.tla`, and `Safety`, `Liveness` and `Ref` in `ScannerProps.tla`. Do not rename anything, do not change `Next`, and do not change `GateRef.tla`.

The skeleton's first run stops with a TLC error. Run `Scanner.cfg` for the spec and `ScannerProps.live.cfg` for your properties and mapping.

## Required interface

| Item | Value |
|---|---|
| Module | `Scanner` (in `Scanner.tla`) |
| CONSTANTS | `Scanners` (the grader uses `{s1, s2}`, model values), `MaxCrashes` (the grader uses 1) |
| VARIABLES | `scanner` (`[Scanners -> {"ready", "reporting", "confirmed"}]`), `buffer` and `ledger` (subsets of `Scanners`: whose report is buffered, whose pallet is booked), `air` (a subset of `Packets`), `up` (`BOOLEAN`), `crashes` (`0..MaxCrashes`) |
| Supplied | `Packets == {"scan", "beep"} \X Scanners`, `vars`, `Next`, `AllConfirmed` |
| You write | `TypeOK`, `Init`, `Spec` (with its fairness) |
| Actions you write | `Report(s)`, `Repeat(s)`, `Accept(s)`, `Commit(s)` (book in the ledger and send the beep), `Beep(s)`, `Drop(p)`, `Crash`, `Restart` |
| Properties (`ScannerProps.tla`) | `Safety`, a state predicate; `Liveness`, a temporal formula |
| Mapping (`ScannerProps.tla`) | `Ref == INSTANCE GateRef WITH pallet <- …` |

## What the grader checks

1. Every name in the table exists.
2. Your own `Scanner.cfg` passes, with every action firing and `AllConfirmed` reached.
3. TLC finds no violation of the hidden checks in the grader's model (two scanners, one crash): the types, when a scanner may turn green and when the server may beep, what may reach the server, that a crash empties the buffer and a commit moves a report out of it, that the ledger and green are never undone, that your mapping moves each pallet along the handbook when the system does the work, and that every scanned pallet is confirmed.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a beep lost after the pallet was booked, with the scanner still waiting; both reports buffered at once; every scanner green in a shift with a crash.
6. Your `Safety` and `Liveness` hold on the reference spec, and between them catch every hand mutant and every systematic mutant that the reference properties catch. A hand mutant that survives is named, with the lesson to revisit.
7. Your spec implements `Ref!Spec` and `Ref!Liveness` in that model: TLC finds that every behavior of the system, seen through your mapping, is a behavior of the handbook and keeps its promise.

A pass covers the grader's model, with two scanners and one crash. It says nothing about a real dock, or about three scanners and two crashes.

Check 3 is where a crash in the wrong place, too little fairness or a mapping that never moves shows up, and check 6 is where a property that is too weak does. The grader does not check that your fairness is the least that works; that part is yours to argue. Write it down before you grade: for each fairness condition, name the real mechanism it stands for and what in the real world would break it. For each action without one, say why the system owes you nothing there. Once the twin is graded, mark your argument against `solutions/checkpoints/CP4-after-14/spec/FAIRNESS.md`, which names the twin's actions too.

## The clock

```sh
./tla check --checkpoint 4 --start
./tla check --checkpoint 4 --twin
```

The first line records the start time locally, and the grader does not read it. The checkpoint has no hints. If the twin does not pass either, do the lessons the grader names and come back to the primary after at least a week.
