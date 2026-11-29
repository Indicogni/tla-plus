<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-ai2 · Answer

**Verdict: flawed.** Tag: `refinement-mapping-wrong`. Revealed by: a witness on the shadow, here the course's `ShadowCheck`.

**What the message got wrong.** Every fact in it is true. TLC finds no violation of either half of `KV!Spec`, all five actions fire, and `BackupFull` is reached. The conclusion, "the three-message protocol is a correct implementation of the atomic store", does not follow. The mapping `store <- Empty` substitutes a constant. The shadow is `Empty`, the map that sends every key to `NoVal`, in every state, so `KVInit` holds, and every step leaves the shadow unchanged, so every step is a stuttering step and `KVStep` holds. Any spec at all, including one that loses every write, would pass this check.

**Why the offered witness did not catch it.** `BackupFull` is a witness on the implementation. It shows the protocol does work: the backup fills. It says nothing about the shadow, and the shadow is what the refinement is about. The protocol did all its work while the mapping looked away. This is the failure lesson 11-02's fold describes, delivered with evidence that sounds conclusive.

**How the course's check shows it.** `ShadowCheck` claims `ShadowNeverMixed`: the abstract store never holds both values at once. Under the assistant's mapping it passes, because the shadow never moves. That passing claim is the red flag, and TLC raises it itself: it warns that the invariant `ShadowNeverMixed` is a constant-level formula that evaluates to TRUE, because under the mapping the shadow mentions no variable at all. After the repair it fails, with a trace in which one key holds `v1` and the other `v2`, which is exactly a witness on the shadow written out by hand. It asks for both values on purpose: a repair that sends every written key to one fixed value, such as `CHOOSE v \in Vals : TRUE`, moves the shadow, passes `KVStep` and reaches `KV!AllWritten`, but never holds both values, so `ShadowCheck` still passes and `./tla` still reports the flaw.

**The repair.** Map `store <- primary`, as in lesson 11-02, and add `ShadowFull == KV!AllWritten` as a second witness in the cfg. The solution files in `output/` do both: the cfg passes with every action firing and both `BackupFull` and `ShadowFull` reached, and `ShadowCheck.cfg` reports `ShadowNeverMixed` violated.

**What the CI suggestion would have done.** A cfg that cannot fail, run on every change, is a green badge with nothing behind it. Every later change to the protocol, including one that loses writes or rolls a key back, would have shown a passing refinement check, and the badge would have been cited as evidence. A refinement cfg belongs in CI only with a witness on the shadow, so that a mapping that stops moving turns the check red.

**Two sentences for the notes.** The message was right that TLC found nothing, but the mapping sent the abstract store to a constant, so every step was a stutter and the check could not fail. The witness it offered was on the protocol, not on the shadow; a witness on the shadow would have been unreachable and exposed it.
