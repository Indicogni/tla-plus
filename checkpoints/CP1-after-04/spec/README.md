<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP1 spec · The bike dock

**Tier:** checkpoint. **Time:** about 60 minutes. Graded by `./tla check --checkpoint 1` and by the three other cfgs in this folder. No AI for this one: write the spec and both properties yourself.

## The requirement

A bike-share station has `Slots` slots and owns `Fleet` bikes, at least as many as it has slots. It opens with every slot filled; the bikes left over wait in the repair shed.

A rider can take a bike from any slot that holds one. A rider can bring a bike back only to a free slot; when every slot is taken, the rider has to wait. A rider whose bike breaks leaves it at the shed instead, which needs no slot. The mechanic puts a mended bike from the shed into a free slot. Nothing else moves a bike.

Above the slots hangs a sign that says either "bikes" or "empty", so that people walking past know whether to stop. Every step that changes the number of docked bikes updates the sign; no other step touches it.

The operator has two requirements, and you write each one in `BikeDockProps.tla`:

- `Safety`: **no bike is ever lost or counted twice, and the sign never lies.**
- `OneAtATime`: **bikes move one at a time.** No step moves two bikes, however the counts come out afterwards.

Turning those sentences into formulas is your job. Write them in terms of `Slots` and `Fleet`, never the grader's numbers: `BikeDockProps.cfg` and the shortcut cfgs run with other constants, so a typed-in 3 fails there.

The skeleton gives you the constants, the variables, `TypeOK`, the witness `SpareInUse`, and the four action names. You write everything else: `Init`, the four action bodies, `Next`, `Spec`, `Safety` and `OneAtATime`. Do not rename anything, and do not edit the cfgs or `MCShortcuts.tla`.

The skeleton's first run stops with a TLC error. Read each message you meet on the way to a pass: it says what is still missing, usually in the shape of the spec or in what an action says about each variable.

## Required interface

| Item | Value |
|---|---|
| Module | `BikeDock` (in `BikeDock.tla`) |
| CONSTANTS | `Slots` (the grader uses 2), `Fleet` (the grader uses 3) |
| VARIABLES | `docked`, `riding`, `shed`, `sign` |
| Supplied | `vars`, `TypeOK`, `SpareInUse` |
| You write | `Init`, `Next`, `Spec` |
| Actions you write | `Rent`, `Return`, `ReportBroken`, `Repair` (no parameters) |
| Properties (`BikeDockProps.tla`) | `Safety`, a state predicate; `OneAtATime`, a property about steps |

## What the grader checks

1. Every name in the table exists.
2. Your own `BikeDock.cfg` passes, with every action firing and `SpareInUse` reached.
3. Hidden checks hold on your spec: about the bikes and the sign, about which moves your actions allow and whether each one can happen whenever the requirement says it may, and that the station never gets stuck.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: an empty dock, every bike in the shed, and a rider waiting at a full dock.
6. Your `Safety` holds on the reference spec, and is violated by every hand mutant and every systematic mutant that the reference property catches. A hand mutant that survives is named with a one-line note from a teammate about what went wrong at the station, and with the lesson to revisit.

The grader judges only `Safety` among your properties, so `OneAtATime` has its own cfgs, which you run on the folder:

- `BikeDockProps.cfg`: both properties hold on your spec, with `Slots = 3` and `Fleet = 4`.
- `MCShortcuts.trolley.cfg` and `MCShortcuts.group.cfg`: a teammate's two shortcuts, a mechanic who docks two bikes in one step and two riders who rent in one step. Each keeps the count right and the sign honest, so `Safety` holds, and each is expected to violate `OneAtATime`. A property that misses either one is too weak.

Run both from the repository root:

```sh
./tla check --checkpoint 1
./tla check checkpoints/CP1-after-04/spec
```

Done when: the grader prints "gate passed", and the second command prints "goal met" for each of the four cfgs.

There are no hint files: the checkpoint measures what you can do alone. The grader's notes on a failed run are feedback on an answer you have already committed to. If it does not pass, revisit the lessons it names. The twin, in `twin/`, is the same task in another domain: take it at least a day after a failed attempt here.
