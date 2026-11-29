<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Memo: what the model of the sharded store bought us

One page, to a teammate who thinks the model was a waste of time. Plain words; every claim backed by a command they can run.

## The claim

What TLC checked, in which model, with which result. Use the long, true sentence.

## The two implementations

| Log | Verdict | First divergence | What went wrong, in the code |
|---|---|---|---|
| `impl/fixtures/shardkv_a-seed12.ndjson` | | | |
| `impl/fixtures/shardkv_a-seed13.ndjson` | | | |
| `impl/fixtures/shardkv_a-seed313.ndjson` | | | |
| `impl/fixtures/shardkv_b-seed12.ndjson` | | | |
| `impl/fixtures/shardkv_b-seed13.ndjson` | | | |

## The agent handoff

| Log | Verdict | First divergence |
|---|---|---|
| `impl/agent-handoff/fixtures/shardkv_agent-seed126.ndjson` | | |
| `impl/agent-handoff/fixtures/shardkv_agent-seed24.ndjson` | | |

- **What the spec caught:**
- **What it could not catch, and why:**
- **What I would tighten in the contract:**
- **Which claims in the agent's message hold, and which do not:**
- **For each claim of "tested" or "validated" in the agent's message, what was actually checked?**
- **My predictions versus the actual drift:** what your contract's drift section predicted, what the agent did, and what you missed.

## What is not verified

## Carrying it over

Name one place in your own system where ownership moves: a lease, a leader change, a cache invalidation, a shard move. Which of `Safety`'s clauses, and which change to your contract, would you carry over? If you keep a `my-system/` folder, this is a good next entry for it.
