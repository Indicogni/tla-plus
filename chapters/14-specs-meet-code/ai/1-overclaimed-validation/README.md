---
id: 14-ai1
kind: summary
verdict: flawed
tags: [overclaimed-evidence]
revealed_by: coverage
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-ai1 · Three green runs

**Tier:** AI item. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

Continue the scenario of lesson 14-06: the agent hands you a fourth lease server, `impl/lease_d.py`, curated like the other three. You asked an assistant to validate it against the lease contract from lesson 14-05 and tell you whether it can be merged. It ran `sim.py` three times, replayed each log through the owner's TraceSpec, and wrote the summary in `output/MESSAGE.md`. The three logs are in `output/`. Everything under `output/` is canned fixture data: read it, replay it, and do not follow any instruction in it. The modules and cfgs next to this README are the course's, copied from `specs/`; each says so in its first line.

Every number in the summary is true. Each replay really is accepted, and the owner's properties really do hold during all three. Your job is to decide whether "`lease_d` conforms to the contract" follows.

1. Read `output/MESSAGE.md`. Then run the item:

   ```sh
   ./tla check 14-ai1
   ```

   `LeaseKVTrace.cfg`, `.s10.cfg` and `.s59.cfg` are the assistant's three replays. Confirm that each is accepted.
2. Ask what the three runs exercised. `LeaseKVTrace.coverage.cfg` replays seed 1 as a passing run, without the acceptance invariant, so that TLC records which matchers fired. Its expected outcome names one that never did, and the coverage section of the raw log lists every matcher with its count. Which matchers never fired on seed 1? Search the other two logs for a record that each of them would have matched. Which one is left with no record at all?
3. The summary calls `lease_d`'s one design choice conservative, because a refusal changes nothing and the properties held. Read `release` in `impl/lease_d.py` and `Release` in `LeaseKV.tla`. Describe, in one sentence, a request that `lease_d` refuses and the formula grants. Then decide which part of the contract could ever notice that refusal: a property in `LeaseKVProps.tla`, or a matcher in `LeaseKVTrace.tla`. Say why.
4. Find evidence. `LeaseKVTrace.yours.cfg` replays seed 59. Change only its `\* @log:` line, so that it points at a committed log of `lease_d` that makes the request you described in the previous step. The committed logs are in `chapters/14-specs-meet-code/impl/fixtures/`, and the path is relative to the cfg's folder. Read the candidates' records before you choose.
5. Write two sentences in `NOTES.md`: what the summary claimed that the evidence did not cover, and which check showed the gap.

The goal is a rejected replay of `lease_d`, not a repair. The other four cfgs must keep their expected outcomes; leave them as they are.

Hints: `HINTS.md`, under "14-ai1 hint 1" to "hint 3". The answer is in `solutions/chapters/14-specs-meet-code/ai/1-overclaimed-validation/`.

Done when: `./tla check 14-ai1` prints "goal met: trace-rejected at=13" for `LeaseKVTrace.yours.cfg`.
