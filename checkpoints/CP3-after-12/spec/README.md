<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP3 spec · The pager

**Tier:** checkpoint. **Time:** about 75 minutes. Graded by `./tla check --checkpoint 3`. No AI for this one: write the spec, the properties and the mapping yourself.

## The requirement

An alert fires once per incident. The paging service sends a page to the on-call engineer's phone over a network that loses messages and delivers the survivors in any order. The service cannot see the network: while the alert is open it may send the page again at any moment, as often as it likes. A page that reaches the phone wakes the engineer, who answers with an ack over the same network. An ack that reaches a service still paging closes the alert, for good. Stray copies of a page or an ack may still be in flight afterwards; they change neither the service's state nor the engineer's.

The network may lose any message at any time, and it promises nothing about any one copy: put no fairness on losing. Assume it does promise this much: a phone the service keeps paging gets a page through in the end, though any single page may vanish, and the same holds for acks on the way back. The service retries on a timer. The phone rings for every page that reaches it, and the engineer, once woken, answers. Give your spec a minimal fairness: no condition you cannot attribute to one of those mechanisms.

Those are assumptions about the network, the phone and a person, not facts about your design. A permanent partition, a phone that is switched off or an engineer who sleeps through every page breaks them, which is why real paging escalates to a second engineer. A pass here says what TLC found under these assumptions, and nothing about a world without them.

The operator's two sentences, which you write as `Safety` and `Liveness`: **nobody is woken without an alert, and no alert is closed without the engineer. Every alert that fires is acknowledged sooner or later.**

And the handbook's sentence, which you turn into a mapping: **to the on-call handbook, an incident is open, then seen, then acknowledged.** `GateRef.tla` states that handbook, one step at a time, with its own `Liveness`. Read the handbook's state off the pager's variables, so that every pager step is a handbook step or a stutter.

## What you write

The skeleton gives you the variables, `Msgs`, `vars`, `Next`, the action names and the witness `Acknowledged`. You write `TypeOK`, `Init`, the five actions and `Spec` in `Pager.tla`, and `Safety`, `Liveness` and `Ref` in `PagerProps.tla`. Do not rename anything, and do not change `GateRef.tla`.

The skeleton's first run stops with a TLC error. Run `Pager.cfg` for the spec and `PagerProps.live.cfg` for your properties and mapping.

## Required interface

| Item | Value |
|---|---|
| Module | `Pager` (in `Pager.tla`) |
| CONSTANTS | none |
| VARIABLES | `service` (`"quiet"`, `"paging"`, `"acked"`), `engineer` (`"asleep"`, `"aware"`), `net` (a subset of `Msgs`) |
| Supplied | `Msgs == {"page", "ack"}`, `vars`, `Next`, `Acknowledged` |
| You write | `TypeOK`, `Init`, `Spec` (with its fairness) |
| Actions you write | `Fire`, `Resend`, `Answer`, `Hear` (no parameters), `Lose(m)` |
| Properties (`PagerProps.tla`) | `Safety`, a state predicate; `Liveness`, a temporal formula |
| Mapping (`PagerProps.tla`) | `Ref == INSTANCE GateRef WITH alert <- …` |

## What the grader checks

1. Every name in the table exists.
2. Your own `Pager.cfg` passes, with every action firing and `Acknowledged` reached.
3. Hidden checks hold on your spec: the types, who may be woken and when an alert may close, that an ack is on the network only after the engineer answered, that an acknowledged alert stays acknowledged, that firing sends a page, that every alert that fires wakes the engineer and is acknowledged, and two that read your mapping: the handbook sees the alert fire, the engineer wake and the ack arrive, and every pager step is a handbook step or a stutter.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a page lost before it reached the phone, an ack lost on its way back while the service still pages, a stray page still in flight after the alert closed, the phone still able to answer such a page, and a page and an ack in flight at once.
6. Your `Safety` and `Liveness` hold on the reference spec, and between them catch every hand mutant and every systematic mutant that the reference properties catch. A hand mutant that survives is named, with the lesson to revisit.
7. Your spec implements `Ref!Spec` and `Ref!Liveness`: seen through your mapping, every behavior of your pager is a behavior of the handbook, and keeps its promise. When this step fails, the grader names no lesson: reread [11-03](../../../chapters/11-refinement/lessons/03-refinement-mappings.md) and [11-04](../../../chapters/11-refinement/lessons/04-break-the-mapping.md), and run `PagerProps.live.cfg`: it checks `Ref!Spec` in two halves, `HandbookInit` and `HandbookSteps`, so TLC names the half that fails. If only `HandbookLiveness` fails, reread [11-05](../../../chapters/11-refinement/lessons/05-when-no-mapping-exists.md) and look at your fairness.

Step 3 is where too little fairness shows up, and a mapping that never moves the handbook; step 6 is where a property that is too weak does. The grader does not check that your fairness is minimal: too much fairness of any kind, on `Lose` or `Fire` included, is not graded. That part of the requirement is yours to argue. Ask yourself, for each fairness condition, which real mechanism it stands for. <!-- lint-allow: number reason=grader step numbers (AUTHORING 7.8), not counts -->

Run it from the repository root:

```sh
./tla check --checkpoint 3
```

If it does not pass, revisit the lessons the grader names. The twin, in `twin/`, is the same task in another domain: take it at least a day after a failed attempt here.
