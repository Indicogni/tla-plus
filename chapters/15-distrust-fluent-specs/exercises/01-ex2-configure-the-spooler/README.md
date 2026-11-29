---
id: 15-01-ex2
tier: core
minutes: 8
lesson: 15-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-01-ex2 · Configure the spooler

**Tier:** core. **Time:** about 8 minutes.

An assistant wrote `Spooler.tla`, a print spooler for one printer, and a three-line cfg. The spec states the requirement as `OnePrinting`. The cfg passes. Three of the configuration-side tags from 15-01 are in those three lines.

1. Run `./tla check 15-01-ex2`. It passes. Before reading on, write down the three tags you suspect.
2. For each line in gap g1 of `Spooler.cfg`, ask what it hides. How many jobs does the model have, and can one job show two jobs printing at once? Which claims does the cfg ask TLC to check, and is the requirement one of them? The comment gives a reason for one end: what else would the switch hide?
3. Rewrite gap g1 with the checks this model needs. Keep `SPECIFICATION Spec`. Run the check and read the trace.

The goal is a violation: once the cfg checks what it should, TLC finds the bug in `Start`. You do not fix the spec in this exercise. The check grades the first two tags; the violation comes before any deadlock, so it cannot see whether you kept the switch. That part is yours: if a switch stays in your cfg, its comment must say what real deadlock it would also hide.

Hints: `HINTS.md`, under "15-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/15-distrust-fluent-specs/exercises/01-ex2-configure-the-spooler/`; open it after you have an answer of your own.

Done when: `./tla check 15-01-ex2` prints "goal met: violation OnePrinting".
