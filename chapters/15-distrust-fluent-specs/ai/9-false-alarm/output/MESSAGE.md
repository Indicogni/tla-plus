<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
## Review: lost update in Counter.tla

**Severity: high.** `Counter.tla` can lose an update, and the passing cfg hides it.

`Release(w)` sets `lock' = NoOne` without checking that `w` holds the lock. Any worker can therefore free a lock held by another worker, and two workers end up inside the critical section together. The trace:

1. `w1` does `Acquire`: `lock = w1`.
2. `w1` does `Read`: `tmp[w1] = 0`.
3. `w2` does `Release`: `lock = NoOne`, although `w2` never held it.
4. `w2` does `Acquire`: `lock = w2`.
5. `w2` does `Read`: `tmp[w2] = 0`.
6. `w1` does `Write`: `count = 1`.
7. `w2` does `Write`: `count = 1`.

Two writes, and `count` is 1: `NoLostUpdate` is false in the last state.

**Suggested fix.** Add `/\ lock = w` to `Release`, so only the holder can free the lock. I'd also add a test with three workers, since the current cfg's two workers make this interleaving easy to miss.
