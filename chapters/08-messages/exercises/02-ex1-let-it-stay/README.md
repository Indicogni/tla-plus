---
id: 08-02-ex1
tier: warm-up
minutes: 5
lesson: 08-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-02-ex1 · Let it stay

**Tier:** warm-up. **Time:** about 5 minutes.

This ledger takes each top-up out of the network when it credits it, so no top-up can arrive twice. It passes. Real networks do not promise that.

1. Run `./tla check 08-02-ex1`. It passes.
2. Change gap g1 so that the message stays in the set when it is credited.
3. Run the check and read the trace. The goal is the violation of `NoDoubleCredit`: you are making the model honest, not fixing the ledger.

Afterwards, look at `Finished`. It fired in the starter. Why can it never fire now?

Hints: `HINTS.md`, under "08-02-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/08-messages/exercises/02-ex1-let-it-stay/`; open it after you have a passing answer of your own.

Done when: `./tla check 08-02-ex1` prints "goal met: violation NoDoubleCredit".
