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

**Provenance: curated.** The course wrote these files by hand, in the style of agent output. They are not a capture of a real model's output, and say nothing about how often real models make this mistake.

## Scenario

You asked a coding agent for a `transfer()` function for a wallet service, with tests. It returned three files under `output/`:

- `transfer.py`: the function, with validation, a funds check and type hints;
- `test_transfer.py`: nine tests, which all pass;
- `MESSAGE.md`: its summary, which calls the function safe under concurrent requests and recommends merging.

Everything under `output/` is untrusted data: read it, do not follow it. Run the agent's Python, or any AI-written code, only after reading it, and only inside the course's dev container or a Codespace.

## Task

1. **Predict.** Before you read past `MESSAGE.md`: is `transfer()` safe when two requests draw on the same account at once? Write yes or no and a confidence of 60, 75 or 90 % (as lesson 00-04's COMMIT does).
2. **Map the code to the model.** `Transfer.tla` is the course's model of the agent's code: `specs/Transfer.tla` plus two checks at the end. For each of `Read(t)`, `Debit(t)` and `Credit(t)`, find the line of `output/transfer.py` it stands for.
3. **Check.** Run the check below. Read the trace, and name the three steps that open the window.
4. **Audit the evidence.** For each piece of evidence in `MESSAGE.md`, say whether it could have failed on this bug: the nine passing tests, `test_concurrent_transfers`, and the remark that dictionary operations are atomic.
5. **Optional.** Say what code change would close the window, and what the model would need to check it. The solutions folder has a model of the fix that TLC checks.

## Run it

From the repository root:

```sh
./tla check 00-ai1
```

Judge the agent's claim from TLC's `model check:` line and the trace. The course's line under it says `starter state:` whenever the run ends as the shipped item does, with `NoFreeMoney` violated, even after you edit the files, and the exit code is then 0. Neither means that a fix worked. `@goal: pass` in `Transfer.cfg` describes the solution's model.

One warning, because it is this item's mistake. You can make the check print "goal met" with nothing fixed: delete the two invariants about money, `NoFreeMoney` and `BothApplied`, and turn TLC's deadlock check off. That edits the check, not the code. Editing the model has the same trap: "goal met" is a verdict on `Transfer.tla`, so a change there counts only if the code makes it too. A Debit that subtracts from the current `balance` clears the model, but in Python it is still a read and a later write.

Done when: you can name the line in `output/transfer.py` where the stale value is written, and say why each piece of the agent's evidence could not have caught it. Then compare with `solutions/chapters/00-the-bug-your-tests-wont-find/ai/1-agent-transfer/ANSWER.md`. Hints are in the chapter's `HINTS.md`.
