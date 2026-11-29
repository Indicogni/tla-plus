<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Turnstile gate (fixture)

A fixture gate for `./tla selftest`. Coin adds one to `paid`, at most `Limit` in all. Push adds one to `passed`, and `passed` may never run ahead of `paid`.

## Required interface

| Item | Value |
|---|---|
| Module | `Turnstile` |
| CONSTANTS | `Limit` (the grader uses 2) |
| VARIABLES | `paid`, `passed` |
| Operators | `vars`, `Init`, `Next`, `Spec`, `TypeOK`, `Coin`, `Push` |
| Properties (`TurnstileProps.tla`) | `Safety` |

## What the grader checks

Your cfg meets its goal; the hidden properties hold; every action fires; the hidden witness is reached; and your `Safety` passes on the reference spec and kills every hand mutant and every killable systematic mutant.
