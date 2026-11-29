<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP3 trace · The name cart

**Time:** about 15 minutes. Answer on paper first; run TLC only to check.

A registrar sells domain names. `NameRegistry.tla` is its intent, for one name: the name is free until a customer registers it, and then it is theirs. `NameCart.tla` is the checkout. A customer puts the free name in their cart, which holds it for them; they pay, and the name is theirs. A cleanup job expires abandoned carts so that held names become free again.

The checkout reads the registrar's owner off its own variables:

```tla
Shadow == IF status = "paid" THEN holder ELSE Nobody

Registry == INSTANCE NameRegistry WITH owner <- Shadow
```

`NameCart.cfg` checks `RegistryInit` and `RegistryStep`, the two halves of `Registry!Spec`, with `Customers = {c1, c2}`. TLC reports `RegistryStep` violated, with this trace. The action names are left out on purpose; the last column is the shadow, computed from the other two.

| State | `status` | `holder` | `Shadow` |
|---|---|---|---|
| 1 | `"free"` | `Nobody` | `Nobody` |
| 2 | `"held"` | `c1` | `Nobody` |
| 3 | `"paid"` | `c1` | `c1` |
| 4 | `"free"` | `Nobody` | `Nobody` |

Read `NameCart.tla` and `NameRegistry.tla`, then answer:

1. At which step does the refinement break? Name it as "from state *i* to state *i* + 1". <!-- lint-allow: number reason=a form for the answer, not a result -->
2. Which action fired on that step? What did the shadow do, and why is that neither a step of `NameRegistry` nor a stuttering step?
3. `NameRegistry` has no action for putting a name in a cart. Why does TLC accept the step from state 1 to state 2? <!-- lint-allow: number reason=state numbers of the trace above, which matches generated/out for NameCart -->
4. Which line of `NameCart.tla` would you change? A teammate proposes changing the mapping instead, to `owner <- Nobody`, and TLC then finds no violation. What do you say to them?

Then check your answers against the trace `./tla` prints, which names each action:

```sh
./tla check checkpoints/CP3-after-12/traces/2-name-cart
```

TLC also prints a warning that `RegistryInit` is checked in the initial state only. Here that is what you want: it is the initial-state half of the intent.

The answer is in `solutions/checkpoints/CP3-after-12/traces/2-name-cart/ANSWER.md`.
