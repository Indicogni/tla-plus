<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP4 trace · The Saturday log

**Time:** about 15 minutes. Answer on paper first; run TLC only to check.

A car park has three spaces and a gate controller that counts them. `Garage.tla` is the contract the controller was built to: a car may enter only while a space is free, a car leaving frees one, and the count survives a reboot. On Saturday the car park overfilled. Operations sent the controller's log.

`GarageTrace.tla` is the TraceSpec. It pins `Garage`'s behaviors to the log: each step matches the next entry with the `Garage` action that explains it, and for a car in or out it also checks the free count the controller logged. A crash and a recovery are logged without a count.

| Entry | `op` | `free` |
|---|---|---|
| 1 | `"enter"` | 2 |
| 2 | `"enter"` | 1 |
| 3 | `"leave"` | 2 |
| 4 | `"enter"` | 1 |
| 5 | `"crash"` | |
| 6 | `"recover"` | |
| 7 | `"enter"` | 1 |
| 8 | `"enter"` | 0 |
| 9 | `"leave"` | 1 |

The log itself is `fixtures/saturday.ndjson`. Read `Garage.tla` and `GarageTrace.tla`, then answer:

1. At which entry will the replay stop? Write the number down before you run anything.
2. Which `Match` action should have explained that entry, and which of its conjuncts is false?
3. Is that entry where the controller went wrong? If not, where did it, and why could the replay not stop there? Name one change to what the controller logs that would make it stop there.
4. Counting the cars the log lets in and out, how many are in the car park after entry 8? The replay never says so. Why not?
5. A teammate proposes: "after a reboot the count is only approximate; let `MatchRecover` accept any count." With that change the whole log is accepted. What do you say?

Then check the first two answers against `./tla`:

```sh
./tla check checkpoints/CP4-after-14/traces/1-garage-log
```

Its `trace validation:` line says how far the spec followed the log. The answer is in `solutions/checkpoints/CP4-after-14/traces/1-garage-log/ANSWER.md`.
