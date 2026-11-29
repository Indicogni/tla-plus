<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Solutions: the sharded store

Reference answers for `capstones/sharded-kv/`. Read them after your memo is written.

| File | What it is |
|---|---|
| `spec/ShardedKV.tla`, `spec/ShardedKVProps.tla` | the reference spec, properties, mapping and symmetry; identical to the starters outside the GAP regions |
| `spec/ShardedKV*.cfg` | the reference cfgs; `ShardedKVProps.wf.cfg` shows that weakly fair clients also pass `Liveness` in this model; `templates/DECISIONS.md`, "Fairness", says why the reference still asks for strong fairness |
| `spec/MCWriteDuringMove.cfg`, `spec/MCNoResend.cfg`, `spec/MCLazyMove.cfg` | the supplied proposals, with the verdict the reference properties give |
| `spec/MCShardedKVTrace*.cfg` | the verdict on every committed log (`@expect: trace-accepted` or `trace-rejected at=k`), and on seed 3 of the agent's code, whose log is kept here in `impl/agent-handoff/fixtures/` |
| `spec/MCEarlyWrite.tla` and its two cfgs | a design that passes `Safety` and fails only the refinement (`templates/PROPERTIES.md`, "What the properties do not say") |
| `spec/Hidden.tla`, `spec/Hidden.cfg` | the planned grader's hidden properties and witnesses (module `GateHidden`; the grader copies it next to your spec) |
| `spec/mutants/M1` to `M10` | the planned grader's hand mutants, each with a one-line `WHAT.md` |
| `templates/` | reference `PROPERTIES.md`, `DECISIONS.md`, `CONTRACT.md` (with its prediction and its changes after the handoff) and `MEMO.md` |

Reproduce every verdict the memo quotes (`Hidden.cfg` is left out: it runs only inside the grader, which renames the module):

```sh
for f in solutions/capstones/sharded-kv/spec/*.cfg; do
  [ "$(basename "$f")" = Hidden.cfg ] || ./tla check "$f"
done
```
