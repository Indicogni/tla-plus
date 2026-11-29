<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-ai1 · Answer

**Verdict: flawed.** Tags: `model-too-small`, `overclaimed-evidence`.

**What the message got wrong.** Every factual sentence is true: TLC finds no violation, every action fires, both witnesses are reached, and the model does let a timeout fire while the request is in flight. The conclusion does not follow, because the model's world is smaller than the agent's. An agent process can crash and restart, and the fix keeps its idempotency key in the process's memory. The message checked the failure that caused the incident and called the property established for all failures.

**What revealed it.** A violation, once the missing failure is in the model. With `Crash` added (status back to `"idle"`, `dedupKey` back to 0, everything else unchanged), TLC reports `AtMostOnce` violated in a short trace: the agent sends, the API charges, the agent crashes, and the restarted agent mints a new key and sends again, so the API charges a second time. The solution files in `output/` are exactly that: the AI's spec plus `Crash`, with the cfg expecting the violation.

**The course check.** `output/MCChargeAgent.cfg` runs the same `Crash` on an agent that keeps its key in a durable journal and finds no violation, with a crash followed by a confirmed booking reached. So the `Crash` you wrote is honest: it loses only what a crash loses. A `Crash` that also cleared the API's `processed` table would make the journal design fail too, and the course check would say so.

**The repair.** Write the key to durable storage before the first send and read it from there on every send. The repaired spec is in `fixed/`: TLC finds no violation of `AtMostOnce` with `MaxTries = 2`, with the reviewer's `Crash` kept, every action firing and both witnesses reached. It still depends on the payments API deduplicating by key, which neither spec can check.

**Two sentences for the notes.** The message treated a model without crashes as evidence for an agent that can crash, and the fix kept its key in exactly the memory a crash erases. The key has to live wherever the intent lives, in durable storage written before the first send, and the API has to honour it.
