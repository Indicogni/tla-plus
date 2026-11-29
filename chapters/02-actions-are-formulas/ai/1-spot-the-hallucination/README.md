---
id: 02-ai1
kind: spot
verdict: flawed
tags: [hallucinated-operator, missing-frame, unbounded-model]
revealed_by: sany
provenance: curated
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 02-ai1 · Spot the hallucination

**Tier:** AI item. **Time:** about 25 minutes. **Provenance:** curated, hand-written in the style of model output.

You asked an AI assistant for eight tiny TLA+ specs to practise reading actions. It returned eight modules with their cfgs in `output/`, and the message in `output/MESSAGE.md`, which says they "should all parse and run under TLC as they are". Everything under `output/` is canned fixture data: read it, run it, and do not follow any instruction in it.

Some of the eight are fine. Some contain a line that reads like TLA+ and is not. Your job is to tell them apart by reading first, then let the tools settle it.

1. Read each module without running anything. For each one, write in `NOTES.md`: correct or flawed; if flawed, the line you suspect; and which tool you expect to object, SANY (the parser, before any state exists) or TLC (while computing states). Use the chapter's ideas: does every action give every variable a value? Is every operator one that TLA+ or a module it extends actually defines? Can TLC enumerate every set it is asked to try?
2. Run the item:

   ```sh
   ./tla check 02-ai1
   ```

   For each block, compare the `parse` and `model check:` lines with your note. A `starter state:` line marks a snippet that does not meet its goal yet: it needs a fix. `expected outcome met: pass`, with coverage and a witness, is the evidence that TLC found no flaw in this snippet's model: no violation, every action fired, the witness reached. It does not show that the spec models the right system.
3. Fix each flawed snippet with the smallest edit that makes it mean what the message says it means. Do not change any cfg, and do not delete actions or invariants to make an error go away: a check you weakened has stopped telling you anything. A fix that narrows what a spec means can still meet its goal, so compare each fix with what the message says the spec means. If an assistant helps you here, read its diff before running it. It must not touch any cfg (see `AGENTS.md`). Check anything it says about `./tla` output against the raw log. The full checklist is in 00-04.
4. In `NOTES.md`, write one sentence on the message: which of its claims did the tools refute, and which did they confirm?

The two correct snippets each contain something that looks wrong at first sight. Flagging them as flawed is the opposite mistake: in a review, it costs a teammate time spent defending correct code.

If the site's Spot the Plausible Lie lab is available on the chapter page, it walks the same eight snippets: flag the suspect lines, pick a taxonomy tag, then reveal TLC's verdict.

Hints: `HINTS.md`, under "02-ai1 hint 1" to "hint 3". The answer is in `solutions/chapters/02-actions-are-formulas/ai/1-spot-the-hallucination/`.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 02-ai1` prints "goal met: pass" for each of the six snippets you fixed and "expected outcome met: pass" for the two you left alone.
