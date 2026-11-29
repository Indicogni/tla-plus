---
id: 05-03-ex2
tier: core
minutes: 8
lesson: 05-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-03-ex2 · Share safely

**Tier:** core. **Time:** about 8 minutes.

The sharing model from the lesson, with the product's rule `WriteNeedsRead` named in the cfg. `Share` lets a user pass on any nonempty set of rights they hold, and TLC finds a guest who can write but not read.

1. Run `./tla check 05-03-ex2` and read the record in the log.
2. Change `Share` (gap g1) so that no share leaves `v` able to write but not read. Think about what `v` holds after the share, not only about `R`. Delete the `\* GAP` marker on its first line when you are done.
3. Run the check until it passes with all four witnesses: a guest who can write, a guest who can only read, a log entry where write alone went to someone who could already read, and a first share that gives a guest both rights at once.

Stopping the violation is easy: forbid sharing write, demand that every share of write carries read with it, or demand that the receiver already reads. Each refuses shares the product allows, and each fails a witness.

Hints: `HINTS.md`, under "05-03-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/05-just-enough-set-theory/exercises/03-ex2-share-safely/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 05-03-ex2` prints "goal met: pass".
