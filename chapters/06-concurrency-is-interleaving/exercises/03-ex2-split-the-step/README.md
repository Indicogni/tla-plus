---
id: 06-03-ex2
tier: core
minutes: 8
lesson: 06-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-03-ex2 · Split the step

**Tier:** core. **Time:** about 8 minutes.

Two web servers each record a like on the same post. The code that runs on each:

```text
def record_like():
    n = cache.get("likes")       # one network call
    cache.set("likes", n + 1)    # another network call
```

A teammate modelled it with a `Read` step that does the whole increment and a `Write` step that does nothing, "because `count = count + 1` is one line". Their model passes. Your job is to make the model match the code.

1. Run `./tla check 06-03-ex2`. The teammate's own cfg passes. Ask yourself whether that is evidence about the code above. The course's `MCLikeCounter.cfg` already objects: it sees the counter move before any server has written.
2. Fill gap g1: `Read(s)` copies the counter into `seen[s]` and changes nothing shared.
3. Fill gap g2: `Write(s)` writes back what this server read, plus one.
4. Before you run it, write down the trace you expect. Then run the check and compare.

The check also runs `MCLikeCounter.cfg`, the course's own test of your two steps: one increment at a time, where every like must be counted and the counter moves only on a write. A split that loses likes even there is not computing "plus one", and a `Read` that changes the counter is not a read. Leave the two `MC` files as they are.

Hints: `HINTS.md`, under "06-03-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/06-concurrency-is-interleaving/exercises/03-ex2-split-the-step/`; open it after you have an answer of your own.

Both cfgs must meet their goals: "goal met: violation NoLostLike" for `LikeCounter.cfg`, and "goal met: pass" for `MCLikeCounter.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 06-03-ex2` prints "goal met: violation NoLostLike".
