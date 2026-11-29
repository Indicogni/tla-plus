<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP1 twin · The laptop lockers

**Tier:** twin. **Time:** about 60 minutes. Graded by `./tla check --checkpoint 1 --twin`, which also runs the nine shortcut cfgs in this folder, and by `LaptopLockersProps.cfg`.

## The requirement

A library lends laptops from a bank of `Lockers` lockers. It owns `Laptops` laptops, at least as many as it has lockers. It opens with every locker filled; the laptops left over wait at the IT desk.

A student can take a laptop from any locker that holds one. A student can give a laptop back only into a free locker; when every locker is full, the student has to wait. A student whose laptop develops a fault hands it in at the IT desk instead, which needs no locker. The IT desk puts a mended laptop into a free locker. Nothing else moves a laptop.

Over the bank is a light, "green" or "red", so that students across the room know whether to walk over. Every step that changes the number of stored laptops updates the light; no other step touches it.

The librarian has two requirements, and you write each one in `LaptopLockersProps.tla`:

- `Safety`: **no laptop is ever lost or counted twice, and the light never lies.**
- `OneAtATime`: **laptops move one at a time.** Judged by the counts, no step may look like two laptops moving, even when the total and the light stay right.

Turning those sentences into formulas is your job. Write them in terms of `Lockers` and `Laptops`, never the grader's numbers: `LaptopLockersProps.cfg` and the shortcut cfgs run with other constants, so a typed-in 4 fails there.

The skeleton gives you the constants, the variables, `TypeOK`, the witness `SpareLent`, and the four action names. You write everything else: `Init`, the four action bodies, `Next`, `Spec`, `Safety` and `OneAtATime`. Do not rename anything, and do not edit the cfgs or `MCShortcuts.tla`.

The skeleton's first run stops with a TLC error. Read each message you meet on the way to a pass: it says what is still missing, usually in the shape of the spec or in what an action says about each variable.

## Required interface

| Item | Value |
|---|---|
| Module | `LaptopLockers` (in `LaptopLockers.tla`) |
| CONSTANTS | `Lockers` (the grader uses 3), `Laptops` (the grader uses 4) |
| VARIABLES | `stored`, `lent`, `atDesk`, `light` |
| Supplied | `vars`, `TypeOK`, `SpareLent` |
| You write | `Init`, `Next`, `Spec` |
| Actions you write | `Borrow`, `GiveBack`, `ReportFault`, `Fix` (no parameters) |
| Properties (`LaptopLockersProps.tla`) | `Safety`, a state predicate; `OneAtATime`, a property about steps |

## What the grader checks

1. Every name in the table exists.
2. Your own `LaptopLockers.cfg` passes, with every action firing and `SpareLent` reached, and each `MCShortcuts` cfg in this folder meets its goal.
3. Hidden checks hold on your spec: about the laptops and the light, about which moves your actions allow and whether each one can happen whenever the requirement says it may, and that the bank never gets stuck.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: an empty bank, every laptop at the IT desk, and a student waiting at a full bank.
6. Your `Safety` holds on the reference spec, and is violated by every hand mutant and every systematic mutant that the reference property catches. A hand mutant that survives is named with a one-line note from a teammate about what went wrong in the library, and with the lesson to revisit.

`OneAtATime` is graded through the shortcut cfgs, which the grader runs alongside your own cfg. Each adds one move a teammate proposed to your `Next`, and each move keeps the count right and the light honest, so a correct `Safety` holds in all nine. The comments in `MCShortcuts.tla` say what each move does.

- `cart`, `pair`, `giveback`, `double`, `desk`, `crowd`, `recall` and `handin` each move two laptops in one step, and expect `OneAtATime` to be violated.
- `loan` moves one laptop, from the IT desk straight to a student. The requirement has no such route, but "one at a time" says how many laptops a step moves, not which routes exist, so this cfg expects `OneAtATime` to hold. Routes are the hidden checks' business.

`LaptopLockersProps.cfg` is not run by the grader. Run it on the folder: both properties must hold on your spec with `Lockers = 2` and `Laptops = 3`. Meeting every goal does not make a property right, so compare yours with the solution after you have committed.

Run both from the repository root:

```sh
./tla check --checkpoint 1 --twin
./tla check checkpoints/CP1-after-04/spec/twin
```

Done when: the grader prints "gate passed", and the second command prints "goal met" for each of the eleven cfgs.

If it does not pass, revisit the lessons the grader names.
