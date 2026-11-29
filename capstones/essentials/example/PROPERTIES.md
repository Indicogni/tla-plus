<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Properties: password reset links

## The owner's sentences

1. A reset link changes the password at most once.
2. At most one link works at any moment.
3. Only a working link changes the password: an expired or replaced one never does.
4. No link works forever.

## Properties

All four live in `ResetLinksProps.tla`. Each mutant is a full copy of `ResetLinks.tla` with one change, marked `MUTANT`; its `MC` wrapper brings in the owner's property through `INSTANCE`, text unchanged.

| Property | Sentence | Formula | Kind | Killed by | What the trace shows |
|---|---|---|---|---|---|
| `AtMostOnce` | 1 | `\A n \in Links : changes[n] <= 1` | invariant | `MCTwoStepReset.cfg`: `violation AtMostOnce` | Two tabs submit the same link. Both handlers read the row as live before either writes it, so both write. |
| `OneLiveLink` | 2 | `Cardinality({n \in Links : link[n] = "live"}) <= 1` | invariant | `MCKeepOldLinks.cfg`: `violation OneLiveLink` | Two requests and nothing else: the second leaves the first live. |
| `OnlyLiveLinksWork` | 3 | `[][\A n \in Links : changes'[n] > changes[n] => link[n] = "live"]_vars` | action property | `MCAcceptStaleLinks.cfg`: `property OnlyLiveLinksWork` | A link that is no longer live, replaced or expired, changes the password. |
| `LinksDie` | 4 | `\A n \in Links : (link[n] = "live") ~> (link[n] \in {"used", "dead"})` | liveness | `MCClockOnArrival.cfg`: `property LinksDie` | A link is created and its email never arrives. With the clock started on arrival, nothing can expire it, and the behavior stutters on a live link forever. |

Notes on the last column, because it is easy to get wrong:

- **`AtMostOnce`.** The trace in your terminal shows tab `a` moving first. Tab `b` first is just as short, so the sentence names neither. What every violating trace shares follows from the mutant's text: `Commit` marks the row used, and a tab whose `Check` comes after that is refused, so both `Check` steps must come before the first `Commit`.
- **`OnlyLiveLinksWork`.** The shortest traces come in two kinds: a second request replaces the link, or the link expires. Both kinds are the same length, so the sentence says "replaced or expired".
- **`LinksDie`.** If the email did arrive, the mutant's `Expire` would stay enabled while the link is live, and weak fairness would force it. So in every counterexample the email never arrives. That is the sentence.

Why `OnlyLiveLinksWork` is an action property: "a step that changes the password uses a live link" talks about the state before the step and the change it makes. No invariant over these variables can say "at the moment it was used, it was live", because by the next state the link is `used`. You would need a history variable that records it, which changes the spec.

Why sentence 2 is not "asking for a new link kills the old one": `OneLiveLink` cannot tell killing from refusing. Add `/\ \A n \in Links : link[n] # "live"` to `Request`, so that the server refuses a new link while one is live, and `ResetLinksProps.cfg` and `.live.cfg` still pass, with full coverage and every witness reached. The mutant only removes steps, so every state it reaches, this spec reaches too, and no invariant can object (`BRIEF.md`, "Break it on purpose"). The owner's requirement is one working link at a time, and sentence 2 says that. Killing rather than refusing is the design in `CONTRACT.md`, and no check here enforces it.

## `LinksDie` follows from its own assumption

Look at `Expire(n)`: it is enabled exactly when `link[n] = "live"`. A link that stayed live forever would keep `Expire(n)` enabled forever, and `WF_vars(Expire(n))` would force it to fire. Every step that ends a link's life leaves it used or dead. So `LiveSpec` implies `LinksDie`, and the passing `ResetLinksProps.live.cfg` checks a consequence of the assumption. Do not copy the pattern "put weak fairness on the action that reaches the goal, then check the goal" and count the pass as evidence.

The property earns its place through two other runs:

- `ResetLinksProps.nofair.live.cfg` fails without the assumption, so the assumption is doing work and `DECISIONS.md` has to name the clock behind it.
- `MCClockOnArrival.cfg` keeps the same words, `WF_vars(Expire(n))`, and still fails. Start the clock on arrival, and a link whose email is lost is never enabled to expire, so the fairness never forces anything. Fairness is a promise about an action, and the code decides when that action is enabled.

The practice system (`../practice/`) has a liveness property that sits further from its assumptions, and a step where weak fairness is not enough.

## Witnesses

| Witness | The state it names | Why only the real work can reach it |
|---|---|---|
| `NewestLinkWorks` | `changes[MaxLinks] = 1 /\ link[1] = "dead"` | link 1 must be created and then die (replaced by the second request, or expired before it); then link 2's email must arrive, a tab must submit it, and the handler must accept it. `MaxLinks = 1` cannot reach it, and neither can a model that never creates link 1 |
| `RaceHandled` | two tabs on the same link, one changed and one refused, and that link is in `raced` | `raced` holds the links two tabs have waited on at the same moment, so this state needs the race the design is about, and then both answers. A model that lets only one tab be in flight at a time cannot get here |

Why a history variable. A state cannot remember its past, and the race leaves no mark once it is over:

- "One tab changed, the other refused, same link" can happen one tab after the other: tab `a` submits and is accepted, then tab `b` submits the used link and is refused. Without `raced`, a model with no race in it would reach the witness.
- "Both tabs waiting on the same link" names the race itself, but it is not enough either. TLC checks invariants, and so witnesses, even in a state that breaks a `CONSTRAINT`; it only stops exploring from there. A model constrained to one tab in flight would still "reach" it. (`solutions/capstones/essentials/impl/agent-handoff/MCResetLinks.frontier.cfg` shows this; open it after the AI step.)

`RaceHandled` needs steps after the race began, and `raced` remembers that it began. No guard reads `raced` and no other variable depends on it, so it changes nothing else in any behavior. You need a variable like this only when the state you want a witness for is about the past.

## The set as a team

`MCAcceptStaleLinks.others.cfg` checks mutant 3 against `AtMostOnce` and `OneLiveLink`, and `MCAcceptStaleLinks.others.live.cfg` checks it against `LinksDie` under `LiveSpec`. Neither finds a violation; every action fires, and the witnesses are reached. A replaced or expired link that still works changes the password once, and once is all `AtMostOnce` forbids. The mutant still kills older links and still lets links expire. Drop `OnlyLiveLinksWork` from the set and that mutant ships.

| Mutant | Passes | Caught only by |
|---|---|---|
| `AcceptStaleLinks` | `AtMostOnce` and `OneLiveLink` (`MCAcceptStaleLinks.others.cfg`); `LinksDie` (`MCAcceptStaleLinks.others.live.cfg`) | `OnlyLiveLinksWork` |

## What `./tla mutate` left alive (stretch)

This step is optional for the essentials track; lesson 15-03 treats mutation properly.

```sh
./tla mutate capstones/essentials/example/ResetLinks.tla --cfg capstones/essentials/example/ResetLinksProps.cfg
```

The mutator judges each mutant by the cfg's invariants and properties only, not by its witnesses or coverage. Expect most mutants to survive. Each survivor gets a verdict:

| Survivor, as `./tla mutate` describes it | Verdict and reason |
|---|---|
| a disjunct of `Next` dropped (`Request`, `Deliver` or `Expire`) | removes behaviors: that action never fires, so no safety property can object (`BRIEF.md`, "Break it on purpose"). Coverage does. |
| `Request`, "frame: … left out of UNCHANGED, `issued' = issued` added" | removes behaviors: `issued' = issued` contradicts `issued' = issued + 1`, so `Request` can never fire. Coverage objects. |
| `Init`, literal `0 -> 1` on the `issued` line | matters. The model starts as if link 1 had been taken but never created: `Request` creates only link 2, nothing is ever replaced, and `OneLiveLink` and the "replaced" half of `OnlyLiveLinksWork` are tested on nothing. With `NewestLinkWorks` written as `changes[MaxLinks] = 1` alone, this mutant passed every check in this folder. That is why the witness also asks for `link[1] = "dead"`: in this mutant link 1 stays `"unissued"`, so the witness cannot be reached. `./tla mutate` still lists it as a survivor, because it does not run witnesses. |
| `Init`, literal `0 -> 1` on the `pick` line | does not matter: `pick[t]` is read only while tab `t` waits, and `Submit` sets it first. |
| `Deliver`, guard 1 replaced by `TRUE` | does not matter to these properties: an email for a link not yet created can arrive and be submitted. The handler refuses it, or accepts it once the link exists and is live, and every property allows both. |
| `Deliver`, guard 2 replaced by `TRUE` | does not matter: a second delivery of the same email adds nothing to a set, so the step changes nothing. |
