<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- lint-allow: number reason=the title numbers the task, it is not a count -->
# CP4 trace 1 · Answer

<!-- lint-allow: number reason=entry numbers are positions in fixtures/saturday.ndjson; at=7 is the committed @expect of GarageTrace.cfg and the line is copied from generated/out -->
**1. Entry 7.** `./tla` prints "the spec followed entries 1 to 6; entry 7 of 9 is the first it cannot match (trace-rejected at=7)".

**2. `MatchEnter`, and its conjunct `free' = Entry.free`.** Follow the contract's count. Three free at the start, then 2, 1, 2 and 1 after entries 1 to 4, each matching what the controller logged. `MatchCrash` and `MatchRecover` keep the count, because `Garage` says a reboot keeps it, so the count is still 1 when entry 7 arrives. `G!Enter` is enabled (one space is free) and makes the count 0. The controller logged 1. No other action matches an `"enter"` entry, so no behavior of the contract explains entries 1 to 7, and the replay stops.

**3. No. The controller went wrong at entry 6, the recovery.** It logged 1 free after letting a car in at entry 7, so it believed 2 free when it came back, which is consistent with restoring the count from before entry 4. Whatever it restored from, it did not restore the count it had. The replay cannot stop at entry 6 because a recovery entry carries no count, and `MatchRecover` has nothing to check it against: any count the controller came back with looks the same in this log. The first entry that exposes the wrong count is the next one that logs a count.

That is the general shape of a divergence. Entry *k* is the first entry no behavior can explain, which tells you the code and the contract had parted ways by then, not that entry *k* is where they parted. The fix to the logging: log the count on recovery too, `{"op":"recover","free":2}`, and check it in `MatchRecover`. `CountedGarageTrace.cfg` in this folder does exactly that, on the same log with the count added, and the replay stops at entry 6 (`trace-rejected at=6`).

**4. Four cars in three spaces.** In: entries 1, 2, 4, 7 and 8. Out: entry 3. The controller logged 0 free at entry 8, so it thought the car park was exactly full. The replay never gets there because it stops at the first divergence: TLC explores only the behaviors that match the log so far, and there are none that match entries 1 to 7. The overfill is in the log; the TraceSpec reports the earlier entry that already shows the code is not the contract.

**5. The change makes the check agree with the incident instead of explaining it.** `LooseGarageTrace.cfg` in this folder makes the teammate's change and the log is accepted (`trace-accepted`), four cars in three spaces included. An accepted log now says much less: a recovery may come back with any count, and the replay picks whichever count makes the entries after it fit. The contract says the count survives a reboot; that is what the operator was promised, and it is the property the code broke. If the business really accepts an approximate count after a reboot, that is a change to `Garage.tla`, made by its owner, with what it costs written down (the barrier can let in a car with no space). It is not a change to the TraceSpec to make a red log green.

If you answered entry 8: you looked for the moment the car park overfilled. The replay looks for the first entry the contract cannot explain, and that comes earlier.
