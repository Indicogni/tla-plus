<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Ferry gate (fixture)

A fixture gate for `./tla selftest`. Buy adds one to `tickets`, at most `Seats` in all. Board adds one to `boarded`, and `boarded` may never run ahead of `tickets`.

## Required interface

| Item | Value |
|---|---|
| Module | `Ferry` |
| CONSTANTS | `Seats` (the grader uses 2) |
| VARIABLES | `tickets`, `boarded` |
| Operators | `vars`, `Init`, `Next`, `Spec`, `TypeOK`, `Buy`, `Board` |
| Properties (`FerryProps.tla`) | `Safety` |

## What the grader checks

Your cfg meets its goal; the hidden properties hold; every action fires; the hidden witness is reached; and your `Safety` passes on the reference spec and kills every hand mutant and every killable systematic mutant.
