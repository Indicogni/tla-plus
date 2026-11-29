<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP4 trace · The quorum read

**Time:** about 15 minutes. Answer on paper first; run TLC only to check.

`QuorumStore.tla` models one setting kept on four replicas, `r1` to `r4`. A writer replaces the old version with a new one. The new version reaches the replicas one at a time, and the writer reports success once `WriteQuorum` of them hold it. After that a reader asks `ReadQuorum` replicas and returns the newest version among their answers. `QuorumStore.cfg` sets both quorums to 2 and checks

```tla
ReadsLatest == result # "none" => result = "new"
```

TLC reports `ReadsLatest` violated, with this trace. The action names are left out on purpose.

| State | `version` | `writer` | `result` |
|---|---|---|---|
| 1 | `r1 :> "old" @@ r2 :> "old" @@ r3 :> "old" @@ r4 :> "old"` | `"writing"` | `"none"` |
| 2 | `r1 :> "new" @@ r2 :> "old" @@ r3 :> "old" @@ r4 :> "old"` | `"writing"` | `"none"` |
| 3 | `r1 :> "new" @@ r2 :> "new" @@ r3 :> "old" @@ r4 :> "old"` | `"writing"` | `"none"` |
| 4 | `r1 :> "new" @@ r2 :> "new" @@ r3 :> "old" @@ r4 :> "old"` | `"done"` | `"none"` |
| 5 | `r1 :> "new" @@ r2 :> "new" @@ r3 :> "old" @@ r4 :> "old"` | `"done"` | `"old"` |

Read `QuorumStore.tla`, then answer:

<!-- lint-allow: number reason=i + 1 is the index of the state after state i, not a count from a run -->
1. At which step does `ReadsLatest` break? Name it as "from state *i* to state *i* + 1", and name the action that fired.
2. Which replicas did the read ask? The trace does not print the set `Q`; say how you know from the table alone.
3. `Read` returns the newest version among the replicas it asks, which is what a quorum read should do. So where is the bug? Say it as a fact about numbers.
4. TLC picked `r1` and `r2` for the write. Would your answers to 1 to 3 change if it had picked another pair?
5. A teammate says: "with three replicas and the same quorum sizes, TLC finds no violation." Is that true, and what does it tell you about four replicas? Give the smallest change to the two quorum constants that would make four replicas safe.

Then check your answers against the trace `./tla` prints, which names each action:

```sh
./tla check checkpoints/CP4-after-14/traces/2-quorum-reads
```

The answer is in `solutions/checkpoints/CP4-after-14/traces/2-quorum-reads/ANSWER.md`.
