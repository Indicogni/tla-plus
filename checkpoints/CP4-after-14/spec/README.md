<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP4 spec · The autosave drill

**Tier:** checkpoint, timed. **Time:** two hours, from a blank page. Graded by `./tla check --checkpoint 4`. No AI for this one: write the spec, the properties and the mapping yourself.

## The requirement

Editors in a web app each save one document. The client sends the save to the server over a network that loses messages and delivers the survivors in any order. The client cannot see the network: while it waits it may send the save again at any moment, as often as it likes. A running server takes a save off the network into its memory. Later it writes the save to disk, and only then sends the client an ok. An ok that reaches a client still waiting shows "saved", for good. Stray copies of a save or an ok may still be in flight afterwards. A save that arrives twice is written twice, which changes nothing.

The server may crash, at most `MaxCrashes` times. A crash empties its memory and leaves the disk alone. A supervisor restarts it, with an empty memory. The network may lose any message, as often as it likes, but it is never cut off for good: a message sent again and again gets through sooner or later. Nothing forces it to lose anything, an editor to save, or the server to crash. The client's retry timer, the server's loop that takes saves in and writes them out, the client's listener and the supervisor are machines: assume the least fairness about the system that makes the promise below hold, and no more.

The product owner's sentences, which you write as `Safety` and `Liveness`: **no editor is told "saved" unless the save is on disk, and nothing reaches the server that an editor did not send. Every editor who presses save hears "saved" sooner or later.**

And the product sheet's sentence, which you turn into a mapping: **to the product sheet, a document is sent, then stored, then confirmed.** `GateRef.tla` states that sheet, one step at a time, with its own `Liveness`. Read each document's state off the service's variables, so that every step of the service is a step of the sheet or a stutter.

## What you write

The skeleton gives you the constants, the variables, `Msgs`, `vars`, `Next` and the witness `AllSaved`, and nothing else. You write `TypeOK`, `Init`, the eight actions and `Spec` in `Autosave.tla`, and `Safety`, `Liveness` and `Ref` in `AutosaveProps.tla`. Do not rename anything, do not change `Next`, and do not change `GateRef.tla`.

The skeleton's first run stops with a TLC error. Run `Autosave.cfg` for the spec and `AutosaveProps.live.cfg` for your properties and mapping.

## Required interface

| Item | Value |
|---|---|
| Module | `Autosave` (in `Autosave.tla`) |
| CONSTANTS | `Clients` (the grader uses `{c1, c2}`, model values), `MaxCrashes` (the grader uses 1) |
| VARIABLES | `client` (`[Clients -> {"editing", "saving", "saved"}]`), `mem` and `disk` (subsets of `Clients`: whose save is in memory, whose is on disk), `net` (a subset of `Msgs`), `up` (`BOOLEAN`), `crashes` (`0..MaxCrashes`) |
| Supplied | `Msgs == {"save", "ok"} \X Clients`, `vars`, `Next`, `AllSaved` |
| You write | `TypeOK`, `Init`, `Spec` (with its fairness) |
| Actions you write | `Save(c)`, `Resend(c)`, `Receive(c)`, `Flush(c)` (write to disk and send the ok), `Hear(c)`, `Lose(m)`, `Crash`, `Restart` |
| Properties (`AutosaveProps.tla`) | `Safety`, a state predicate; `Liveness`, a temporal formula |
| Mapping (`AutosaveProps.tla`) | `Ref == INSTANCE GateRef WITH doc <- …` |

## What the grader checks

1. Every name in the table exists.
2. Your own `Autosave.cfg` passes, with every action firing and `AllSaved` reached.
3. TLC finds no violation of the hidden checks in the grader's model (two clients, one crash): the types, when a client may hear "saved" and when the server may send an ok, what may reach the server, that a crash empties the memory and a write to disk moves a save out of it, that the disk and "saved" are never undone, that your mapping moves each document along the sheet when the service does the work, and that every editor who presses save hears "saved".
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: an ok lost after the save reached the disk, with the editor still waiting; both saves in memory at once; every editor saved in a run with a crash.
6. Your `Safety` and `Liveness` hold on the reference spec, and between them catch every hand mutant and every systematic mutant that the reference properties catch. A hand mutant that survives is named, with the lesson to revisit.
7. Your spec implements `Ref!Spec` and `Ref!Liveness` in that model: TLC finds that every behavior of your service, seen through your mapping, is a behavior of the sheet and keeps its promise.

A pass covers the grader's model, with two clients and one crash. It says nothing about the real autosave service, or about three clients and two crashes.

Check 3 is where a crash in the wrong place, too little fairness or a mapping that never moves shows up, and check 6 is where a property that is too weak does. The grader does not check that your fairness is the least that works; that part is yours to argue. Write it down before you grade: for each fairness condition, name the real mechanism it stands for and what in the real world would break it. For each action without one, say why the system owes you nothing there. Once the spec is graded, mark your argument against `solutions/checkpoints/CP4-after-14/spec/FAIRNESS.md`.

## The clock

Start it, then write:

```sh
./tla check --checkpoint 4 --start
```

It records the time in `.tla-out/checkpoint-4.start` and nothing else: the grader does not read it, and nobody else sees it. Grade when you are done, or when two hours are up, whichever comes first:

```sh
./tla check --checkpoint 4
```

A pass within the two hours is a pass of the drill. A pass that took longer is still a pass of the spec; write down how long it took. The checkpoint has no hints. If it does not pass, revisit the lessons the grader names. The twin, in `twin/`, is the same task in another domain: take it at least a day later, with the clock running again.
