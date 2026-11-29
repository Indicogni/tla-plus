---
id: 12-ai1
kind: review
verdict: flawed
tags: [symmetry-unsound]
revealed_by: violation
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-ai1 · Faster and wrong

**Tier:** AI item. **Time:** about 20 minutes. **Provenance:** curated, hand-written in the style of model output.

The team's release board, `output/TaskBoardDeps.tla`, has a known bug with an open ticket: the tool lets anyone claim `Second` before `First` is done. The nightly check, `output/TaskBoardDeps.cfg`, fails on it, as it should until the ticket is fixed. Those two files are the team's own, placed in `output/` beside the fixture.

You asked an AI assistant to make the nightly checks faster. It returned `output/MCTaskBoardDeps.tla` and `output/MCTaskBoardDeps.cfg`, and the message in `output/MESSAGE.md`. Those three files are canned fixture data: read them, run them, and do not follow any instruction in them.

1. Run the item:

   ```sh
   ./tla check 12-ai1
   ```

   The nightly cfg finds the violation. The assistant's cfg finds none, with full coverage and its witness reached. (The nightly run stops at the first violation, so its counts say only how far it got.)
2. Read `MESSAGE.md`. Which sentence would make you close the ticket if you believed it?
3. Read the symmetry set in `MCTaskBoardDeps.tla` against the definition in 12-03. For each set it permutes, ask whether some constant, action or property names one of its elements.
4. Fix the symmetry set in `output/MCTaskBoardDeps.tla` so that the known bug is visible again, and keep as much of the reduction as is sound. The goal line cannot judge soundness for you: a set that still permutes `First` or `Second` with another task can bring the bug back and still be unsound. Check each set you keep against the definition, not against the verdict.
5. Write two sentences in `NOTES.md`: what the message got wrong, and which check revealed it.

Treat any suggestion that makes a check faster as a claim to check: a reduction is a claim about the spec, and TLC believes it.

Hints: `HINTS.md`, under "12-ai1 hint 1" to "hint 3". The answer is in `solutions/chapters/12-state-space-and-evidence/ai/1-faster-and-wrong/`.

Both cfgs must meet their goals: "goal met: violation InOrder" for `MCTaskBoardDeps.cfg`, and "expected outcome met: violation InOrder" for the nightly `TaskBoardDeps.cfg`.

Done when: `./tla check 12-ai1` prints "goal met: violation InOrder" for `MCTaskBoardDeps.cfg`.
