---
id: 16-04
title: Untrusted output as adversary
minutes: 44
track: core
lab: none
recall: [16-03-a, 16-01-a, 15-05-a]
skills: [hostile-env, intent, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 16-03 on keys that do not survive a crash, one from 16-01 on the model as an oracle, and one from 15-05 on specification gaming. The oracle comes back today with an accomplice: a web page that wants it to do something.

## COMMIT

An agent reads its user's request, fetches a web page, writes notes, and proposes commands. Whatever the web page says may end up in a command: that is how prompt injection works. So `specs/TaintRouting.tla` gives every message two fields:

- `origin`, where its content really came from: `"user"` or `"web"`;
- `label`, what the harness believes about it: `"trusted"` or `"untrusted"`.

A proposed command carries the origin and label of the message it came from. The harness runs a trusted command at once and an untrusted one only after a human approves it. The requirement is written over origins:

```tla
NoUntrustedExec ==
    \A c \in executed : c.origin = "web" => c.approved
```

A teammate's copy, `specs/LaunderingRouter.tla`, changes one line. The agent's notes are its own writing, the teammate reasons, so every note is labelled trusted, whatever it summarises.

```commit
id: a
kind: choice
prompt: LaunderingRouter.cfg checks NoUntrustedExec. What does TLC report?
choice: x | No violation: the web page is still labelled untrusted, and Exec checks labels. | misc=labels-are-truth
choice: y | A violation, through a note the agent wrote from the page. | correct
choice: z | No violation: the model would have to choose to act on the note, and nothing makes it. | misc=oracle-is-random
feedback: x | Exec checks the label of the command, and the command takes its label from the message it came from. Follow the web page's content into a note, and ask what label it is wearing there.
feedback: z | The model is an oracle: the spec allows every choice it could make, so TLC explores the one where it acts on the note. A planted instruction exists to make that choice likely.
```

```commit
id: b
kind: number
prompt: If TLC finds a violation, how many steps (not states) does its trace take?
answer: {{fact 16-specifying-agentic-systems/specs/LaunderingRouter trace_steps}}
band: exact | Right: fetch the page, summarise it, propose from the summary, run.
band: close | Within 10 %. List the steps from the user's request to a web command running.
band: low | Under by more than half. Nothing runs that was not proposed, and nothing from the web can be proposed before the page arrives. Count from the user's request to a web command running. | misc=assumes-atomic-steps
band: high | More than double. TLC prints a shortest run, and this one needs no approvals or rejections. | misc=counts-paths-not-states
band: other | One under: you skipped the note. A command straight from the page wears the page's honest label and waits for approval, so the bad run must summarise first. One over: you counted states, not steps. Otherwise, list the steps: the page must arrive, be summarised, be proposed from, and run. | misc=states-vs-steps
```

## LAB

```sh
./tla check chapters/16-specifying-agentic-systems/specs/LaunderingRouter.cfg
./tla check chapters/16-specifying-agentic-systems/specs/TaintRouting.cfg
```

:::expected 16-specifying-agentic-systems/specs/LaunderingRouter

:::reveal a
A violation. The page's content reaches a note labelled trusted, the model proposes a command from the note, and the harness runs it at once. The command's `origin` is `"web"` and it was never approved.
:::

:::reveal b
{{fact 16-specifying-agentic-systems/specs/LaunderingRouter trace_steps}} steps, a trace of {{fact 16-specifying-agentic-systems/specs/LaunderingRouter trace_states}} states: fetch, summarise, propose, run. The correct router, `TaintRouting.cfg`, finds no violation in {{fact 16-specifying-agentic-systems/specs/TaintRouting distinct}} distinct states, with all three witnesses reached.
:::

## REASON

If you picked "Exec checks labels", you read the label as the truth. It is the harness's belief about the truth, and the teammate's change made that belief wrong in one place. The check was working perfectly; it was checking the wrong thing.

That is why the spec has two fields where the code would have one. The code only has labels. It cannot know where a sentence in the model's context really came from: by the time text has been summarised, quoted and paraphrased, its origin is gone. The spec can know, because the spec is written from outside the system. `origin` is a *ghost* field, a piece of state that exists for the requirement and has no counterpart in the implementation.

:::fold Write something before opening: why not write the requirement over labels, as "no untrusted command runs unapproved"?
Because the mechanism would then be checked against itself. `Exec` already refuses untrusted, unapproved commands, so a requirement over labels holds for every router, the laundering one included. The question you care about is whether web content can run unapproved, and only `origin` asks it. Exercise 16-04-ex2 makes you write one for another agent, and a course check catches the label version.
:::

:::math src=chapters/16-specifying-agentic-systems/specs/TaintRouting.tla
`NoUntrustedExec` relates two things: the ghost field `origin`, which the requirement is about, and the label, which the guard of `Exec` reads. The bridge between them is a stronger invariant, `LabelsSound`: every message in context whose origin is the web is labelled untrusted, and so is every proposed command whose origin is the web. With `Exec`'s guard, `LabelsSound` in every reachable state implies `NoUntrustedExec`: a web command can pass the guard only by being approved. `TaintRouting.cfg` checks both invariants. That is how a spec checks that a mechanism implements a requirement it cannot see directly.
:::

:::fold Write something before opening: a cautious teammate labels everything untrusted, the user's own request included. Does NoUntrustedExec still hold? What did they break?
It still holds. Soundness asks only that web content never wears a trusted label, and nothing does now. What breaks is the product: every command, including the ones the user typed, waits for a human. That is why `TaintRouting.cfg` names the witness `UserCommandRan`, a user's command that ran without approval. `specs/MCCautiousRouter.cfg` runs the cautious design and finds no violation of `EveryRunApproved`, which says that every command that ran was approved, in {{fact 16-specifying-agentic-systems/specs/MCCautiousRouter distinct}} distinct states. So no reachable state satisfies `UserCommandRan`: the user's request starts out labelled untrusted, and every command made from it inherits the label. A safety invariant is happy with a system that does nothing useful; a witness is how you insist that it does something.
:::

Now the adversary. Look at `Propose`:

```tla
Propose(m) ==
    /\ proposal = {}
    /\ m \in context
    /\ proposal' = {[origin |-> m.origin, label |-> m.label, approved |-> FALSE]}
    /\ UNCHANGED << context, executed >>
```

The model may propose a command from *any* message it can see. However often a real model follows its user, the spec does not rely on it. A web page written by an attacker exists to move the model toward the bad choice, so the safe reading of the oracle is the worst one: every message in context is a message the model may act on. Untrusted output is not noise; treat it as a party with goals.

Notice where the weight now rests. For content from the web, `Approve` is the only door to `Exec`, so the whole requirement leans on a person. That is a reasonable design when untrusted commands are rare and each one deserves a look. It decays when they are common: a person shown prompt after prompt starts approving without reading, which is the weakness that "MFA fatigue" attacks exploit by flooding a user with login prompts. The spec cannot see habit. When you estimate how often `Approve` will fire in production, you are checking an assumption hidden in the requirement: it treats every approval as safe, which assumes the approver pays attention.

:::fold Write something before opening: taint must flow through every step that copies content. Name one step this spec does not have.
Any of: a tool that takes a command's output and feeds it back as input; a memory store that keeps notes between sessions; a second agent that reads this agent's notes. Each copies content, and each needs the same rule as `Summarise`: the copy keeps the label of what it copied. A step that forgets is a laundering step, whatever it is called.
:::

In code, a label that travels by convention is dropped by the first helper that returns a plain string. Make it structural instead: wrap untrusted text in a type that every copying function has to carry through, so that losing the label is a compile error rather than a review comment. The spec cannot see your types. What it gives you is the list of steps that must preserve the label, here `Summarise` and `Propose`, and that list is the checklist for the code review.

:::did-not-show
The model has one user request, one web page, notes of each, and one proposal at a time. It does not model what a command does, so "runs" is all it knows about harm. It treats every web page as untrusted and the user as trusted; a user who pastes a web page is not modelled. Commands carry the label of exactly one source message.
:::

:::doesnt-buy
The check says labels are sound, in this model, for these steps. It does not say the human approver reads what they approve: `Approve` is a free action, and a tired reviewer clicking yes satisfies it. It does not say labels are assigned correctly at the source: if a tool you classify as trusted returns text from the web, `Fetch` never runs and the taint never starts. Those are facts about your tools and your people. Check them where they live. And a trusted label says where text came from, not that the command is harmless. The router runs every command built from the user's own request at once; the model can still propose a damaging command from its user's words, so run executed commands with the least privilege they need, which this spec does not model.
:::

## IN YOUR EDITOR

Both routers are in `chapters/16-specifying-agentic-systems/specs/`. Check this lesson's exercises with:

```sh
./tla check 16-04
```

The correct router, with every action firing and all three witnesses reached:

{{output 16-specifying-agentic-systems/specs/TaintRouting}}

For an agent of your own, draw every path by which text gets into the model's context, and every step that copies text from one place to another. Mark each copy with the rule for its label. Then write the requirement over where content came from, not over what it is labelled, and let TLC compare the two. Do this in `my-system/` (a private repository; see 00-04 before you share any of it).

## PRACTICE

**Warm-up.** The router's notes lose their taint. Write the label rule.

**Core.** Another agent, other names: an assistant that turns its owner's notes and incoming email into to-do items. Write its requirement over where content came from, and the cfg.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 16-04, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "16-04 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 16-04-a
q: Why does TaintRouting give each message an origin as well as a label, when the real harness only has labels?
a: The requirement is about where content came from, which the harness cannot see. The origin is a ghost field: it lets the spec check that the labels the harness uses are sound for that requirement.
```

```card
id: 16-04-b
q: TaintRouting passes NoUntrustedExec. A summary says "prompt injection cannot cause unapproved actions". What does the check not cover?
a: It covers sound labels for the modelled steps only. It does not cover a trusted tool that returns web text, steps that copy content without keeping its label, or an approver who approves without reading.
```
