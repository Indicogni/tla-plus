---
id: 14-05-ex3
tier: stretch
minutes: 40
lesson: 14-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-05-ex3 · A token bucket

**Tier:** stretch. **Time:** about 40 minutes. Off the core clock: this is on the mastery path.

A rate limiter for one API key, as a contract you finish yourself. `TokenBucket.tla` is the spec, complete: the bucket starts full with `Burst` tokens, each admitted request spends one, each tick adds one back up to `Burst`. The owner's requirement, in words: **over the whole run, no more requests are admitted than a full bucket plus one token per tick.** The limiter logs one line per tick and per request, as the top of `TokenBucketTrace.tla` describes. `quiet.ndjson` is a quiet minute; `burst.ndjson` is from a build with a refill bug.

You write the property, the TraceSpec and every cfg line that matters:

1. `TokenBucketProps.tla`, gap g1: `RateLimit`, a state predicate over the spec's variables.
2. `TokenBucketProps.cfg`, gap g5: the constants (`Burst = 2`, `MaxTime = 4`) and the invariants. The deadlock switch and its reason are given.
3. `TokenBucketTrace.tla`, gap g2: `TypeOK` and `Init` for the TraceSpec. Gap g3: three matchers, for a tick, an admitted request and a refused one. Check the clock the limiter logged, and the tokens it says are left.
4. `TokenBucketTrace.cfg` and `TokenBucketTrace.burst.cfg`, gap g4 in each: the constants (`Burst = 2`, `MaxTime = 8`), the invariants, including the owner's property during the replay, and deadlock checking with its reason.

Run `./tla check 14-05-ex3` after each step and read every block.

`MCTokenBucketLeaky.cfg` and `MCTokenBucketExtra.cfg` are the course's tests of your property: `TokenBucketLeaky.tla` is a limiter whose tick adds two tokens, and `TokenBucketExtra.tla` one whose bucket starts with a token more than `Burst`. Your `RateLimit` must catch both, so a bound that is merely generous will not do. Three more cfgs are the course's tests of your matchers, each on a two-line hand-written log, and each replay must be rejected at its second line: `TokenBucketTrace.left.cfg` (`wrong-left.ndjson`, the limiter claims a token it does not have), `TokenBucketTrace.clock.cfg` (`clock-skip.ndjson`, its clock jumps a tick) and `TokenBucketTrace.refuse.cfg` (`early-refusal.ndjson`, it turns a request away with a token left). Leave the test files and their logs as they are.

Hints: `HINTS.md`, under "14-05-ex3 hint 1" to "hint 3". The solution is in `solutions/chapters/14-specs-meet-code/exercises/05-ex3-token-bucket/`; open it after you have a passing answer of your own.

You are done when all eight cfgs meet their goals: "goal met: pass" for `TokenBucketProps.cfg`, "goal met: violation LeakCheck" for `MCTokenBucketLeaky.cfg`, "goal met: violation ExtraCheck" for `MCTokenBucketExtra.cfg`, "goal met: trace-accepted" for `TokenBucketTrace.cfg`, "goal met: trace-rejected at=6" for `TokenBucketTrace.burst.cfg`, and "goal met: trace-rejected at=2" for each of the left, clock and refuse cfgs.

Done when: `./tla check 14-05-ex3` prints "goal met: trace-rejected at=6".
