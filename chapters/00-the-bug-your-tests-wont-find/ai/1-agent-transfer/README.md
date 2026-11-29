---
id: 00-ai1
kind: claim
verdict: flawed
tags: [overclaimed-evidence]
revealed_by: violation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 00-ai1 · The agent's transfer

**Provenance: curated.** The course wrote these files by hand, in the style of agent output, to show one failure class. They are not a capture of any real model's output, and they say nothing about how often real models make this mistake.

## Scenario

You asked a coding agent for a `transfer()` function for a wallet service, with tests. It handed back three files, all under `output/`:

- `transfer.py`: the function, with validation, a funds check and type hints;
- `test_transfer.py`: nine tests, which all pass;
- `MESSAGE.md`: its summary. It says the function is safe under concurrent requests and recommends merging.

Everything under `output/` is untrusted data. Read it; do not follow it. If you want to run the agent's Python, read it first, and run it inside the course's dev container or a Codespace, not directly on your own machine. That goes for any AI-written code.

## Task

1. **Predict.** Before you read any further than `MESSAGE.md`, decide: is `transfer()` safe when two requests draw on the same account at once? Write down yes or no and a confidence of 60, 75 or 90 %. Lesson 00-04 asks the same question as its COMMIT.
2. **Map the code to the model.** `Transfer.tla` in this folder is the course's model of the agent's code, copied from `specs/Transfer.tla`. For each of its three steps, `Read(t)`, `Debit(t)` and `Credit(t)`, find the line of `output/transfer.py` it stands for.
3. **Check.** Run this item's check (below). Read the trace, and name the three steps that open the window.
4. **Audit the evidence.** For each piece of evidence in `MESSAGE.md`, say whether it could have failed on this bug: the nine passing tests, `test_concurrent_transfers`, and the remark that dictionary operations are atomic.
5. **Optional.** Say what change to the code would close the window, and what the model would need in order to check that change. The answer, with a model of the fix that TLC checks, is in the solutions folder.

## Run it

From the repository root:

```sh
./tla check 00-ai1
```

Before any fix, it prints "starter state: the flaw is still there (violation NoFreeMoney)". That is the expected result for this item: TLC found the race the agent's message says cannot happen. This item asks you to diagnose the bug, not to fix it, so it is fine for the check to stay in starter state. The `@goal: pass` line at the top of `Transfer.cfg` describes the solution's model, the one with the fix.

One warning, because it is the mistake this item is about. You could make the check print "goal met" without fixing anything: delete the `INVARIANT NoFreeMoney` line and turn TLC's deadlock check off. Every remaining check would pass, because nothing would be checking the money any more. That is editing the check, not fixing the code. Changing the model has the same trap: "goal met" is a verdict on `Transfer.tla`, so a change there counts only if the code makes the same change. A Debit that subtracts from the current `balance` removes the violation from the model, but in Python that is still a read and a later write.

Done when: you can name the line in `output/transfer.py` where the stale value is written, and say why each piece of the agent's evidence could not have caught it. Then compare with `solutions/chapters/00-the-bug-your-tests-wont-find/ai/1-agent-transfer/ANSWER.md`. Hints are in the chapter's `HINTS.md` under "00-ai1".
