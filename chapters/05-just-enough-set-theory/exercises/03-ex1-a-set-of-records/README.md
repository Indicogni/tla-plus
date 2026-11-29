---
id: 05-03-ex1
tier: warm-up
minutes: 5
lesson: 05-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-03-ex1 · A set of records

**Tier:** warm-up. **Time:** about 5 minutes.

`TypeOK` says the audit log is a sequence of entries: `log \in Seq(Entry)`. The starter writes `Entry` with `|->`, which makes one record, not a set of them.

1. Run `./tla check 05-03-ex1`. TLC stops with an error the first time a share adds a record to the log. Your terminal shows only "Evaluating invariant TypeOK failed."; open the file on its `raw log:` line and read the message there: what did TLC try to look inside?
2. Fill gap g1: `Entry` is the set of every record with fields `from`, `to` and `rights`, where `from` and `to` are users and `rights` is a set of rights.
3. Run the check.

This exercise checks only `TypeOK`. The model still has the sharing bug from the lesson; the Core exercise deals with it.

Hints: `HINTS.md`, under "05-03-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/05-just-enough-set-theory/exercises/03-ex1-a-set-of-records/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 05-03-ex1` prints "goal met: pass".
