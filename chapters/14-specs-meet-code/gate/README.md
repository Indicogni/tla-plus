<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-gate · The bin service

**Tier:** gate. **Time:** about 60 minutes. Graded by `./tla check --gate 14`. No AI for this one: write the TraceSpec, the property and the answer yourself.

## The requirement

A warehouse keeps stock in two bins, `"A"` and `"B"`, both empty when a shift starts. The bin service handles three requests, and logs one JSON line for each request it carries out:

| Line | Meaning |
|---|---|
| `{"ev":"restock","bin":"A","qty":3}` | `qty` units were added to the bin |
| `{"ev":"pick","bin":"A","qty":1,"left":2}` | `qty` units were taken out of the bin; `left` is what the bin holds afterwards |
| `{"ev":"move","from":"A","to":"B","qty":2,"left":0}` | `qty` units went from one bin to the other; `left` is what the source bin holds afterwards |

The service's contract says that a pick or a move may take only units that are in the bin it takes them from. A restock may add any amount. The service decides what is left, and logs it; whether it decided correctly is what the replay is for.

Two shifts' logs are in `logs/north.ndjson` and `logs/south.ndjson`. The skeleton already holds both as `TraceNorth` and `TraceSouth`, so the modules need no generated `TraceLog`. `Trace` is the north log; a cfg can switch it with `CONSTANT Trace <- TraceSouth`.

Write `TypeOK`, `Init` and the three matchers in `BinTrace.tla`, so that each step matches the next line under the contract and checks what the service logged. Write the cfg. In `BinTraceProps.tla`, write the warehouse's rule as `Safety`: **no bin ever holds less than nothing.** Then decide which of the two logs diverges, and at which entry (the k-th record; the file's first line is a comment, not a record), and write the answer as `Divergence`.

## Required interface

| Item | Value |
|---|---|
| Module | `BinTrace` (in `BinTrace.tla`) |
| CONSTANTS | none; `Bins`, `TraceNorth`, `TraceSouth` and `Trace` are supplied definitions |
| VARIABLES | `stock` (units in each bin), `l` (lines matched so far) |
| Supplied | `vars`, `Entry`, `Next`, `Spec`, the witness `Accepted` |
| You write | `TypeOK`, `Init`, and the matchers `Restock`, `Pick`, `Move` (no parameters) |
| Cfg (`BinTrace.cfg`) | checks the north log, must pass with every action firing and `Accepted` reached |
| Properties (`BinTraceProps.tla`) | `Safety`, a state predicate; `Divergence`, a pair `<<"north" or "south", entry>>` |

## What the grader checks

1. Every name in the table exists.
2. Your own cfg passes on the north log, with every action firing and `Accepted` reached.
3. Hidden checks hold on your spec replaying the log that diverges: the replay stops at the right entry, no bin goes below empty, and `Divergence` names the right log and line. During that replay the grader also tries your `Pick` and `Move` on steps of its own choosing, each one a step the contract forbids or a step whose `left` disagrees with the spec, and your matchers must refuse every one. It also evaluates your `Safety` at states that break the rule, one for each bin.
4. Every matcher fires under the hidden checks.
5. The hidden witness is reached: the replay gets as far as the entry before the divergence.
6. Your `Safety` holds on the reference TraceSpec, and is violated by every hand mutant, each a TraceSpec that checks the contract wrongly. A mutant that survives is named, with the lesson to revisit.

A failed hidden check is named, with the lesson to revisit. The grader does not show the steps it tried.

Run it from the repository root:

```sh
./tla check --gate 14
```

Hints: `HINTS.md`, under "14-gate hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help". The twin, in `twin/`, is the same task with another log format and protocol: take it at least a day after a failed attempt here.
