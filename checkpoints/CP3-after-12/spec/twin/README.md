<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP3 twin · The uplink

**Tier:** twin. **Time:** about 75 minutes. Graded by `./tla check --checkpoint 3 --twin`. No AI for this one: write the spec, the properties and the mapping yourself.

## The requirement

An operator issues one command per pass. The ground station transmits it to a spacecraft over a radio link that loses packets and delivers the survivors in any order. The station cannot see the link: while the command is unconfirmed it may transmit the command again at any moment, as often as it likes. A command packet that reaches the craft makes it carry the command out and reply over the same link. The command is idempotent: carrying the same command out twice is harmless. A reply that reaches a station still sending confirms the command, for good. Stray copies of a command or a reply may still be in flight afterwards; they change neither the station's state nor the craft's.

The radio may lose any packet at any time, and it promises nothing about any one copy: put no fairness on dropping. Assume it does promise this much: a command the station keeps transmitting reaches the craft in the end, though any single packet may vanish, and the same holds for replies on the way down. The station retries on a timer, and the craft acts on every command packet that reaches it. Give your spec a minimal fairness: no condition you cannot attribute to one of those mechanisms.

Those are assumptions about the radio and the craft, not facts about your design. A craft out of contact for good, or one that has failed, breaks them. A pass here says what TLC found under these assumptions, and nothing about a world without them.

The mission rules, which you write as `Safety` and `Liveness`: **the craft never acts on a command nobody issued, and the station never reports a command done that the craft did not carry out. Every command that is issued is confirmed sooner or later.**

And the operations manual's sentence, which you turn into a mapping: **to the manual, a command is issued, then executed, then confirmed.** `GateRef.tla` states that manual, one step at a time, with its own `Liveness`. Read the manual's state off the uplink's variables, so that every uplink step is a manual step or a stutter.

## What you write

The skeleton gives you the variables, `Packets`, `vars`, `Next`, the action names and the witness `Confirmed`. You write `TypeOK`, `Init`, the five actions and `Spec` in `Uplink.tla`, and `Safety`, `Liveness` and `Ref` in `UplinkProps.tla`. Do not rename anything, and do not change `GateRef.tla`.

The skeleton's first run stops with a TLC error. Run `Uplink.cfg` for the spec and `UplinkProps.live.cfg` for your properties and mapping.

## Required interface

| Item | Value |
|---|---|
| Module | `Uplink` (in `Uplink.tla`) |
| CONSTANTS | none |
| VARIABLES | `station` (`"idle"`, `"sending"`, `"confirmed"`), `craft` (`"waiting"`, `"done"`), `link` (a subset of `Packets`) |
| Supplied | `Packets == {"cmd", "reply"}`, `vars`, `Next`, `Confirmed` |
| You write | `TypeOK`, `Init`, `Spec` (with its fairness) |
| Actions you write | `Issue`, `Repeat`, `Execute`, `Confirm` (no parameters), `Drop(p)` |
| Properties (`UplinkProps.tla`) | `Safety`, a state predicate; `Liveness`, a temporal formula |
| Mapping (`UplinkProps.tla`) | `Ref == INSTANCE GateRef WITH command <- …` |

## What the grader checks

1. Every name in the table exists.
2. Your own `Uplink.cfg` passes, with every action firing and `Confirmed` reached.
3. Hidden checks hold on your spec: the types, when the craft may act and when the station may confirm, that a reply is on the link only after the craft carried the command out, that a confirmed command stays confirmed, that issuing sends a command packet, that every issued command is carried out and confirmed, and two that read your mapping: the manual sees the command issued, carried out and confirmed, and every uplink step is a manual step or a stutter.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a command packet lost before it reached the craft, a reply lost on its way down while the station still sends, a stray command still in flight after confirmation, the craft still able to act on such a command, and a command and a reply in flight at once.
6. Your `Safety` and `Liveness` hold on the reference spec, and between them catch every hand mutant and every systematic mutant that the reference properties catch. A hand mutant that survives is named, with the lesson to revisit.
7. Your spec implements `Ref!Spec` and `Ref!Liveness`: seen through your mapping, every behavior of your uplink is a behavior of the manual, and keeps its promise. When this step fails, the grader names no lesson: reread [11-03](../../../../chapters/11-refinement/lessons/03-refinement-mappings.md) and [11-04](../../../../chapters/11-refinement/lessons/04-break-the-mapping.md), and run `UplinkProps.live.cfg`: it checks `Ref!Spec` in two halves, `ManualInit` and `ManualSteps`, so TLC names the half that fails. If only `ManualLiveness` fails, reread [11-05](../../../../chapters/11-refinement/lessons/05-when-no-mapping-exists.md) and look at your fairness.

Step 3 is where too little fairness shows up, and a mapping that never moves the manual; step 6 is where a property that is too weak does. The grader does not check that your fairness is minimal: too much fairness of any kind, on `Drop` or `Issue` included, is not graded. That part of the requirement is yours to argue. Ask yourself, for each fairness condition, which real mechanism it stands for. <!-- lint-allow: number reason=grader step numbers (AUTHORING 7.8), not counts -->

Run it from the repository root:

```sh
./tla check --checkpoint 3 --twin
```

If it does not pass, revisit the lessons the grader names.
