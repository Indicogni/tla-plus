---
id: 07-05-ex3
tier: stretch
minutes: 30
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07-05-ex3 · Readers and writers

**Tier:** stretch. **Time:** about 30 minutes. Off the core clock: this is on the mastery path.

A shared document. Any number of readers may be inside at once. A writer needs the document to itself: no reader inside, and no other writer. Each reader and each writer goes in once, does its work, and comes out. You do not have to be fair to writers.

The skeleton `ReadersWriters.tla` gives you the two global variables, `reading` and `writing` (the sets of readers and writers inside now), `TypeOK`, and the witnesses `TwoReading` and `SomeoneWriting`. Everything else is yours.

1. Run `./tla check 07-05-ex3`. TLC stops before it computes a state: your cfg has to give the constants first.
2. Fill gap g1 of `ReadersWriters.tla`: `Exclusive`, in the `define` block, over `reading` and `writing`.
3. Fill gap g2: the `reader` and `writer` processes. Choose the labels yourself; they must be unique across the whole algorithm. Think about where each label goes before you write it: what must a writer check, and in the same step as what?
4. Fill gap g1 of `ReadersWriters.cfg`: the whole cfg. Two readers and two writers, as model values, are enough. Name `TypeOK` and `Exclusive` as invariants.
5. Run the check. Then break your own spec once on purpose: move one label so that a writer checks in one step and enters in the next, and read TLC's trace. Move it back.

`ReadersWritersProps.tla` is the course's check of your `Exclusive`: it asks your definition about five sample situations (a reader with a writer, two writers, all readers, one writer, nobody) by putting chosen values in place of the variables. An `Exclusive` that is `TRUE` everywhere, or that forbids two readers, fails there. Leave that file and its cfg as they are.

Hints: `HINTS.md`, under "07-05-ex3 hint 1" to "hint 3". The solution is in `solutions/chapters/07-pluscal/exercises/05-ex3-readers-and-writers/`; open it after you have a passing answer of your own.

Both cfgs must meet their goals: "goal met: pass" for `ReadersWriters.cfg` and for `ReadersWritersProps.cfg`, with every action firing and both witnesses reached.

Done when: `./tla check 07-05-ex3` prints "goal met: pass".
