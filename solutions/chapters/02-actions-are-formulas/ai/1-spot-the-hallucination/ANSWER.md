<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 02-ai1 · Answer

**Verdict: flawed.** Six of the eight snippets are flawed; two are correct. Tags: `hallucinated-operator` (four), `missing-frame` (one), `unbounded-model` (one).

| Snippet | Verdict | Who objects | The line | The smallest fix |
|---|---|---|---|---|
| `StepLog` | flawed, `hallucinated-operator` | SANY: "Cannot find source file for module Sequence" | `EXTENDS Naturals, Sequence` | `Sequences` |
| `WaterTank` | flawed, `hallucinated-operator` | SANY: "Unknown operator: `Min'" | `level' = Min(level + 1, 4)` | an `IF ... THEN ... ELSE`, or define `Min` in the module |
| `TicketCounter` | flawed, `hallucinated-operator` | SANY: no definition of the symbol `:=` | `serving' := ...` | `serving' = ...` |
| `Doorbell` | flawed, `hallucinated-operator` | SANY: a parse error on that line; the raw log says it did not expect `"ringing"` after `!=` | `chime != "ringing"` | `chime # "ringing"` |
| `Turnstile` | flawed, `missing-frame` | TLC: "not completely specified by action Coin" | `Coin` never mentions `passed` | add `/\ UNCHANGED passed` |
| `PageCounter` | flawed, `unbounded-model` | TLC: "the right side of \IN is not enumerable" | `Init == pages \in Nat` | a finite range, `pages \in 0..3` (see below) |
| `WallClock` | correct | nobody | | |
| `CookieJar` | correct | nobody | | |

The fixed modules are in `output/` next to this file. Each one's cfg is unchanged except for its header (`@expect` becomes pass and `@goal` is removed), and TLC finds no violation, every action fires and the witness is reached.

**PageCounter needs a range, not a point.** The message says the counter "may start at any reading". `Init == pages = 0` would also meet the goal, because the cfg cannot tell one starting reading from several, but it changes what the spec means. No finite model keeps "any reading"; the smallest fix that stays closest is a range of starting readings. `0..3` is one choice of bound, a restriction TLC needs, not part of the original meaning.

**The two correct snippets.** `(hour % 12) + 1` looks like an off-by-one, and it is not: 12 goes to 1, 11 to 12, every other hour to the next. The parentheses are not decoration; TLA+ gives `%` and `+` overlapping precedence, and SANY insists on them (`PrecedenceClock.tla` in this folder, course-written, is `WallClock` without them, and its cfg expects that parse error). `jar \div 2` uses `\div`, the integer division that Naturals defines, and both new values in `Share` are computed from the old `jar`, so the cookies taken and the cookies left always add up. The evidence for "no flaw found" (the taxonomy's `correct` tag) is the same as for every passing check in this course: no violation, every action fired, the witness reached. It says TLC found no flaw in this model, not that the snippet models the right system.

**What the message got wrong.** "They should all parse and run under TLC as they are" was false for six of eight. Four never reached TLC at all. "Written in standard TLA+ and use only the standard modules" was false for the same four: one names a module that does not exist and three use operators no standard module defines. Its description of each spec's *intent* was accurate, which is what makes the snippets plausible: the meaning is right and the TLA+ is not.

**What the tools could and could not tell you.** SANY and TLC caught every flaw here, because each was a mistake in the text or in what TLC can compute. Neither would catch a snippet that parses, runs, and models the wrong system; that is what witnesses, coverage and invariants are for, from chapter 03 on.

**Two sentences for the notes.** The message claimed eight runnable specs; SANY rejected four (a misspelt module and three borrowed operators) and TLC stopped on two (a missing frame and an infinite initial set). The descriptions of what each spec meant were right, which is why reading alone is not enough: run it.
