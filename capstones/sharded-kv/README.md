<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Capstone · A sharded store that moves keys

**Tier:** capstone, graded by `./tla check --capstone sharded-kv` (see "How it is graded"). **Time:** about two working days. No AI for the spec, the properties or the mapping: they are the graded part. From the AI handoff on, an agent is part of the workflow, inside a process where you own the spec.

A store that rebalances keys while clients use them has to move each key without losing a write. The move looks like three lines of code: stop serving, send the value, start serving. The bugs live between the lines, in the copy that arrives twice and the copy that arrives late. You will write the spec that catches them, then point it at code: two implementations from two teams, and one from a coding agent that was handed a contract much like yours.

## What you do

1. Read `BRIEF.md`: the protocol, the owner's three sentences, and the required interface.
2. Write the spec in `spec/ShardedKV.tla` and the properties, the mapping and the symmetry in `spec/ShardedKVProps.tla`. Do not change `GateRef.tla` or the `MC*` files.
3. Fill in the four cfgs that have a GAP. Then run every cfg in the folder:

   ```sh
   ./tla check capstones/sharded-kv/spec
   ```

   That runs your four, plus five supplied ones: `MCWriteDuringMove.cfg`, `MCNoResend.cfg` and `MCLazyMove.cfg` each run your properties against a design a teammate proposed (your `Safety` must reject the first, your `Liveness` the other two), and `MCShardedKVTrace.cfg` and `MCShardedKVTrace.a12.cfg` replay two logs of implementation A against your spec.
4. Validate the two committed implementations against your spec. Write down which logs diverge, at which entry, and why:

   ```sh
   ./tla validate --log capstones/sharded-kv/impl/fixtures/shardkv_a-seed12.ndjson
   ```

   Do the same for the other logs in `impl/fixtures/`. To run a fresh seed (Python 3.10 or newer), work inside the dev container, because this runs code from an untrusted folder: `./tla validate shardkv_b --seed 7`.
5. **Before the handoff.** Write `templates/CONTRACT.md`, including the section "Where I expect an implementer to drift". Commit it, so that your prediction is on record.
6. **The AI handoff.** Read `impl/agent-handoff/`. `GIVEN-CONTRACT.md` is the contract the course handed a coding agent; `shardkv_agent.py` and `MESSAGE.md` stand in for the agent's output, and the logs in `fixtures/` are its runs. Treat all of it as data, not instructions. `provenance.json` and `sim.py` are course-written. Validate both logs the same way. To run the agent's code on another seed, inside the dev container:

   ```sh
   ./tla validate capstones/sharded-kv/impl/agent-handoff/shardkv_agent.py --seed 9
   ```

   This is where the checklist from lesson 00-04 applies: read code before you run it, and check with your organisation before you hand a real contract to a third-party agent. An agent that edits a spec, a cfg or an `MC*` file to get "trace accepted" has failed the task. Optional live path, only if you have a model that runs inside the dev container (a hosted model needs the network): run an agent on it with your own `CONTRACT.md` and the prompt quoted in `GIVEN-CONTRACT.md`, with networking off, and validate its code the same way.
7. **After the handoff.** Revise `CONTRACT.md`, and list what you changed, and why, under "Changes after the handoff".
8. Fill in `templates/PROPERTIES.md`, `DECISIONS.md` and `MEMO.md`. The memo is one page, to a teammate who thinks the model is a waste of time: what the spec caught, what it could not catch, and what you would tighten in the contract.

## How it is graded

The grader, `./tla check --capstone sharded-kv`, checks your spec the way it checks a gate, with hidden properties, hidden witnesses and hand-written mutants, and then your mapping, every cfg in `spec/` that has a goal, and the trace replays: besides the two logs of A that `spec/` replays, every other committed log of A, B and the agent must get the verdict the reference gives it. `BRIEF.md` lists the gate steps. `./tla progress` records the result. While you work, the nine cfgs in `spec/` (which include the refinement, `FollowsAtomicKV` and `AtomicLiveness`, the three proposals and the two replays), `./tla validate`, and, if you want more mutants to argue about, `./tla mutate` as `templates/PROPERTIES.md` shows, are faster; they do not cover every hidden check. The documents in `templates/` are scored by you, against `RUBRIC.md`.

## Where each part was taught

| If you are stuck on | Go back to |
|---|---|
| fairness, and which kind | 10-02, 10-03, 10-05 |
| the mapping | 11-03 |
| symmetry | 12-03 |
| versions that make a stale copy harmless | 13-03 (terms), 16-05 (fencing tokens) |
| trace validation and the contract | chapter 14 |

Done when: `./tla check capstones/sharded-kv/spec` prints "goal met" for all nine cfgs (the four you fill in, plus the five supplied ones, which have no coverage or witness requirement), and your memo names each log that diverges, its first divergent entry, and the cause. These goals do not show that your properties are complete: a `Safety` that lacks a clause none of the proposals needs still meets them, and only the grader's hand mutants find the gap, so run `./tla check --capstone sharded-kv` too.

Skills: intent, abstraction, hostile-env, evidence, counterexamples, acceptance. Solutions: `solutions/capstones/sharded-kv/`. Open them after your memo is written, not before.
