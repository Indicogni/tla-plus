<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP2 trace · One stamp per coffee

**Time:** about 10 minutes. Answer on paper first; run TLC only to check.

`LoyaltyPoints.tla` models a coffee chain's loyalty service. Each till reports a purchase once, as a message on a network that is a set, so a message can be received again later, in any order. The service awards a stamp for each message it handles and writes the purchase id into its ledger, `stamps`. To avoid double stamps it remembers the id of the last message it handled, `lastId`, and skips a message with that id.

The chain's rule is defined in the module:

```tla
OneStampPerPurchase ==
    \A i, j \in 1..Len(stamps) : i # j => stamps[i] # stamps[j]
```

`LoyaltyPoints.cfg` checks it, and TLC reports it violated, with this trace. The action names are left out on purpose.

| State | `net` | `lastId` | `stamps` |
|---|---|---|---|
| 1 | `{}` | `NoId` | `<<>>` |
| 2 | `{[id \|-> u1]}` | `NoId` | `<<>>` |
| 3 | `{[id \|-> u1], [id \|-> u2]}` | `NoId` | `<<>>` |
| 4 | `{[id \|-> u1], [id \|-> u2]}` | `u1` | `<<u1>>` |
| 5 | `{[id \|-> u1], [id \|-> u2]}` | `u2` | `<<u1, u2>>` |
| 6 | `{[id \|-> u1], [id \|-> u2]}` | `u1` | `<<u1, u2, u1>>` |

Read `LoyaltyPoints.tla`, then answer:

1. Label each step, from state 1 to 2 through state 5 to 6, with the action that fired and its argument, as in `Report(u1)`. Which purchase got a second stamp? <!-- lint-allow: number reason=state numbers of the trace above, which matches generated/out for LoyaltyPoints -->
2. The service has a duplicate check. Why did it let that message through? Say what the service would have to remember instead.
3. The engineer who wrote the check tested it against a queue that keeps messages in order and sometimes delivers the message at its head twice in a row. Would this bug have shown up there? What does the set let the network do that this queue cannot, and which step of the trace uses it?

Then check your answers against the trace `./tla` prints, which names each action but not its argument: read that from the variables that changed.

```sh
./tla check checkpoints/CP2-after-08/traces/2-loyalty-points
```

The answer is in `solutions/checkpoints/CP2-after-08/traces/2-loyalty-points/ANSWER.md`.
