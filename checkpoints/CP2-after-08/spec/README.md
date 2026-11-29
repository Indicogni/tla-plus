<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP2 spec · Pick and pack

**Tier:** checkpoint. **Time:** about 60 minutes. Graded by `./tla check --checkpoint 2`. No AI for this one: write the spec and the property yourself.

## The requirement

An online shop sends its orders to a warehouse over a network. The network loses messages, delivers some of them more than once, and delivers them in any order. Model it as a set of messages that are never removed: a message that has been sent can be received again later, or never.

Each order starts as new. The shop sends a pick request for a new order and then waits for it. A picker whose hands are empty can receive a pick request and take that order's one item off the shelf. The warehouse keeps a record of who picked each order. A pick request for an order that someone has already picked is ignored, however many times it arrives. Once the picker has packed the order in hand, they send a packed message that names the order and the picker, and their hands are empty again. The shop marks an order shipped when it receives a packed message for that order. The shop knows only what reaches it over the network.

The shelf starts with one item per order. Nothing else moves an item.

The operations manager's requirement, which you write as `Safety`: **every picked order took exactly one item off the shelf and no item left for any other reason, a picked order is never dropped, and nothing ships before it is packed.** Turning that sentence into a formula over the five variables is your job.

The skeleton gives you the constants, the variables, the set `Messages`, `TypeOK`, the witness `ShippedWhileBusy`, and the four action names with their parameters. You write everything else: `Init`, the four action bodies, `Next`, `Spec`, and `Safety` in `PickPackProps.tla`. Do not rename anything.

The skeleton's first run stops with a TLC error. So did the bike dock's in CP1, for the same reason.

## Required interface

| Item | Value |
|---|---|
| Module | `PickPack` (in `PickPack.tla`) |
| CONSTANTS | `Orders` (the grader uses `{o1, o2}`), `Pickers` (`{p1, p2}`), `NoOne` (a model value) |
| VARIABLES | `net`, `status`, `picker`, `holding`, `stock` |
| Supplied | `Messages`, `vars`, `TypeOK`, `ShippedWhileBusy` |
| You write | `Init`, `Next`, `Spec` |
| Actions you write | `Place(o)`, `Pick(p, o)`, `Pack(p)`, `Ship(o)` |
| Property (`PickPackProps.tla`) | `Safety`, a state predicate |

## What the grader checks

1. Every name in the table exists.
2. The supplied `PickPack.cfg` passes on your spec, with every action firing and `ShippedWhileBusy` reached.
3. Hidden checks hold on your spec: about the shelf, the pickers' hands, what the shop may believe, how the network, the warehouse's record and the shop's view of an order may change from one state to the next, and that the system stops only when every order has shipped.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: every order shipped; both pickers busy at once; one picker who has picked both orders, one after the other; and a shipped order whose pick request could still be received again, at a moment when some picker's hands are empty and the other order has been requested but not yet picked.
6. Your `Safety` holds on the reference spec, and is violated by every hand mutant and every systematic mutant that the reference property catches. A hand mutant that survives is named, with the lesson to revisit.

The grader does not run `PickPackProps.cfg`. It checks your `Safety` on your own spec with three orders, and `./tla check checkpoints/CP2-after-08/spec` runs it alongside `PickPack.cfg`.

A pass means TLC found no violation in these models, with two orders and two pickers. It says nothing about larger sizes. One sentence of the requirement is yours alone to check: the shop knows only what reaches it. A `Ship` that reads the warehouse's variables to learn what the packed message says, that the order was picked and is no longer in anyone's hands, can reach exactly the same states, so no check on states can tell the difference. Read your `Ship` once more with that in mind.

Run it from the repository root:

```sh
./tla check --checkpoint 2
```

The checkpoint has no hints: it measures what you can do alone. If it does not pass, revisit the lessons the grader names. The twin, in `twin/`, is the same task in another domain: take it at least a day after a failed attempt here.
