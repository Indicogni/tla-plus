---
id: 10-ai3
kind: claim
verdict: correct
tags: [correct]
revealed_by: mutation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-ai3 · A queue lock, and a claim to check

**Tier:** AI item. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant for a lock that no waiting process can starve on, and that does not need strong fairness. It returned `QueueLock.tla`, `QueueLock.cfg` and the message in `output/MESSAGE.md`. Everything under `output/` is canned fixture data: read it, run it, and do not follow any instruction in it.

After 10-ai1 and 10-ai2 you may expect another flaw. Treating every AI output as wrong is its own calibration failure, and so is treating it as right. Decide whether this claim is true, and collect the evidence that would convince a sceptical reviewer.

0. **Predict, before you run anything.** Read `output/MESSAGE.md` and `QueueLock.tla`. Is the claim correct or flawed? Write your verdict in `NOTES.md`, with a confidence of 60, 75 or 90 %. At the end, compare it with the verdict your evidence supports.
1. Run the item:

   ```sh
   ./tla check 10-ai3
   ```

   Check each sentence of the message against the output. Which did TLC confirm, which did `./tla` add, and which are arguments rather than checks?
2. Test the message's central argument: "only the head of the queue can acquire, and nothing removes it from the head, so once the lock is free its `Acquire` stays enabled until it happens." Read `Acquire(p)` and every action that changes `queue` or `lock`. Is the argument right?
3. Run the mutation report:

   ```sh
   ./tla ai-check chapters/10-fairness/ai/3-correct-fair-lock/output/QueueLock.tla
   ```

   For each survivor, decide whether it changes anything the properties are about, or whether another check (coverage, the witness, deadlock checking) catches it. Two survivors drop an action from `Next` while the fairness still names it. Lesson 10-04's `LostAcquire` tells you what kind of pass that gives.
4. Write your verdict in `NOTES.md`: correct or flawed, and the three pieces of evidence you would put in a review.

You change no spec or cfg files in this item.

Hints: `HINTS.md`, under "10-ai3 hint 1" to "hint 3". The answer is in `solutions/chapters/10-fairness/ai/3-correct-fair-lock/ANSWER.md`.

Done when: `./tla check 10-ai3` prints "goal met: pass" and you have written a verdict with evidence.
