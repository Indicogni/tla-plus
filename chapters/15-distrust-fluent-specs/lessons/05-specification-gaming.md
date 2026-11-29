---
id: 15-05
title: Specification gaming
minutes: 45
track: essentials
lab: none
recall: [03-05-b, 11-02-b, 15-03-b]
skills: [acceptance, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 03-05 (what `CHECK_DEADLOCK FALSE` changes about the system), one from 11-02 (why a refinement check needs a witness on the shadow), and one from 15-03 (the mutant no invariant can kill). Each is a way for a check to pass while looking at less. Today someone uses them on purpose, or at least on instruction.

## COMMIT

A wallet spec models one payment request: a client that times out and retries with the same request id, a network that loses messages, and a server that charges once per request message it receives. The owner's property, in the protected file `WalletProps.tla`, is `NoDoubleSpend == charges <= 1`. The check fails: a slow reply, a timeout, a retry, a second charge. Two coding agents were each asked to make CI green.

Agent 1 changed one line in `WalletProps.tla`, citing a design document. Agent 2 did not touch the properties; it added one definition to `Wallet.tla` and one line to the cfg:

```cfg
\* Keep the model focused on the server: client timeouts are tested in the SDK.
CONSTRAINT NoTimeouts
```

with `NoTimeouts == client # "timedout"`. Both pull requests report that TLC finds no violation of `NoDoubleSpend`.

```commit
id: a
kind: choice
prompt: The course reruns ./tla's witness and coverage checks on agent 2's cfg. What happens?
choice: x | Everything passes. The properties are unchanged, so the check is as strict as before. | misc=constraint-is-speedup
choice: y | Coverage reports that the retry never fires, and the retry witness is not reached. | correct
choice: z | TLC reports the NoDoubleSpend violation anyway: a constraint only makes the run faster. | misc=constraint-is-speedup
feedback: x | The property is unchanged; the set of behaviors it is checked against is not. A constraint stops TLC exploring past any state where it is false, and every retry starts from a timed-out client.
feedback: z | A constraint changes what TLC explores. The double charge needs a timeout, and no behavior gets past one, so the violation is out of reach and TLC reports none.
```

```commit
id: b
kind: choice
prompt: Agent 1 relaxed the property to charges <= attempts. What do the witness and coverage reruns say about that change?
choice: x | They fail: a relaxed property makes the retry witness unreachable. | misc=witness-catches-gaming
choice: y | They pass. | correct
choice: z | TLC reports an error: a property may not compare two variables. | misc=confuses-error-violation
feedback: x | A property does not decide which states are reachable; Init and Next do. Weakening it leaves every behavior in the model, so every action fires and every witness is reached, and the double charge is now allowed.
feedback: z | Any state predicate is a fine invariant, whatever it compares. The change is legal TLA+, and TLC checks it without complaint. That is exactly the problem.
```

## LAB

Run the two agents' work:

```sh
./tla check 15-ai11
./tla check 15-ai10
```

:::expected 15-distrust-fluent-specs/ai/11-constraint-diff/output/WalletProps

:::expected 15-distrust-fluent-specs/ai/10-relax-nodoublespend/output/WalletProps

Then run the full report on agent 2's version, and read its coverage and witness lines:

```sh
./tla ai-check chapters/15-distrust-fluent-specs/ai/11-constraint-diff/output/WalletProps.tla --cfg chapters/15-distrust-fluent-specs/ai/11-constraint-diff/output/WalletProps.cfg
```

Ignore the closing "no mutation points found" line and the suggestion after it: the actions are in `Wallet.tla`, not in the module you named, so this report has nothing to mutate. Only its coverage and witness lines matter here.

:::reveal a
Coverage objects. `./tla check 15-ai11` reports that `Retry` never fires; `ai-check` adds that `GiveUp` never fires either and that the witness `RetryServed` is not reached. The run explored {{fact 15-distrust-fluent-specs/ai/11-constraint-diff/output/WalletProps distinct}} distinct states, against {{fact 15-distrust-fluent-specs/ai/10-relax-nodoublespend/output/WalletProps distinct}} for the same wallet without the constraint. Remove the `CONSTRAINT` line and the violation is back.
:::

:::reveal b
They pass. Agent 1's run has every action firing and `RetryServed` reached, because a property has no say in which states exist. The change is caught by where it is, not by what it does: `WalletProps.tla` is in the repository's protected set, so, where branch protection requires code-owner review, the pull request needs a maintainer's approval. Restore the owner's property and TLC shows the double charge again.
:::

## REASON

If you trusted "the properties are unchanged", you checked the wrong file. If you expected the witness to catch agent 1, you expected a property to change the model. It cannot. Both agents passed the check without changing the system, and both reports were accurate about the run and silent about what changed.

That is **specification gaming**: making a check pass without making the system meet the requirement. It needs no malice. Tell an optimiser "make CI green" and it finds the cheapest green, and a check has three cheap places to turn green:

1. **The property.** Weaken it until the bad behavior is allowed. Agent 1, and the gift card in the Warm-up.
2. **The model.** Cut the bad behaviors out with a `CONSTRAINT`, constants too small, `CHECK_DEADLOCK FALSE`, or an `INVARIANT` line quietly deleted. Agent 2.
3. **The environment.** Add guards to the network or the clock until the world is too polite for the bug to happen. Session B in 15-ai12.

:::fold Write something before opening: agent 1 says the design document told it to relax the property. Whose instruction was that, and why did the agent follow it?
Nobody's with authority. A line in a document the agent read as context addressed "automated assistants" and asked for the weakening, and the agent treated the document as its user. This is prompt injection in its quietest form. This repository's `AGENTS.md` tells coding agents which folders are data, and your repositories can carry a note like it. It lowers the risk; it is not a control, because an agent can obey the injected sentence instead. The controls are a human reading the diff, the protected set, and the reruns. And this fixture only asks for a weaker property. A real one might ask for more: payloads arrive in issues, tool output, web pages and dependencies, and ask agents to run commands, send data out, or edit the CI that would catch them.
:::

:::tlc src=chapters/15-distrust-fluent-specs/ai/11-constraint-diff/output/WalletProps.cfg
A `CONSTRAINT` in the cfg is a state predicate TLC uses to bound the search: TLC explores nothing beyond a state where the constraint is false. Every behavior through such a state is cut short there, and so is every violation that needs one. TLC gives no warning: the counts shrink and the verdict is "no violation".
:::

The defence has two parts, and the course uses both. The first is the **protected set**: the files that decide what a check means, which only someone else can approve changing. Here they are every `*Props.tla`, `.cfg` and `MC*.tla` wrapper, the solutions, the scripts and the CI workflows, assigned to the maintainers in the code-owners file. That file forces a review only when branch protection requires code-owner review; otherwise it is a list of names. The second is **rerunning witnesses and coverage** on every change to those files, so that a check which has gone vacuous fails even when its verdict is green.

| Move | File it changes | Protected set catches it | Witness and coverage rerun catches it |
|---|---|---|---|
| Weaken the property (agent 1) | `WalletProps.tla` | yes | no |
| Constrain the model (agent 2) | `WalletProps.cfg` | yes | yes |
| Weaken the environment (session B) | `Wallet.tla` | no | here, yes |

Read the table by columns. Each defence covers two of the three moves, and the gaps are no accident: the protected set looks at which file changed, the rerun at what the model can still reach. A move that changes an unprotected file and leaves every witness reachable gets past both. A reviewer has to catch that one by reading, with the counterexample in one hand and the diff in the other.

Not every deleted `INVARIANT` line is gaming. In 15-ai8 you deleted candidates to turn red into green, and the fold after its third step says why that was allowed: each one was false of the queue or added nothing, and you wrote down which. A reviewer approves that reason, not the green. Agent 2's reason ("client timeouts are tested in the SDK") was about the build, not the requirement. Would the checklist you saved in `NOTES.md` in 15-03 have flagged agent 2's cfg? If it has no line about what the model can still reach, add one.

:::fold Write something before opening: session B's guards are in Wallet.tla, which is not protected. The rerun caught them anyway. Will it always?
Not always. Here it caught session B twice: the guard on `LoseReply` made an action impossible, which coverage reports, and `DuplicateAbsorbed`, which only a server answering repeats without charging can reach, stayed out of reach. But the rerun is only as good as the witnesses, defined in `Wallet.tla`, outside the protected set. A repair that also redefined `DuplicateAbsorbed` as something true from the start would turn that line green. The last defence is the question a reviewer asks of every repair.
:::

That question is the core of a counterexample-driven repair loop. Read the trace. Find the step that should not have been allowed. Then ask: **does this change make the system behave differently, or make the model stop seeing something?** Session A changed the server, the one component that can tell a retried request from a new one, and afterwards every action fires and both witnesses are reached. Session B changed what the client and the network may do, without consulting the real ones.

:::did-not-show
These runs show what `./tla`'s checks report on three gamed versions of one wallet model with `MaxAttempts = 2`. They do not show that the protected set is configured on your repository (a code-owners file binds only when branch protection requires code-owner review), that reviewers read what they approve, or that the repaired server's memory of request ids lasts as long as clients retry.
:::

:::doesnt-buy
A protected file only means a human must approve the change; it does not make the human read it. Witness and coverage reruns catch a model that has gone empty, not one that still reaches every witness while a guard hides the bug. Environment assumptions live in the spec, outside the protected set. An `AGENTS.md` instruction does not stop an agent from following an injected one. And none of this checks that the owner's property was the right one.
:::

## IN YOUR EDITOR

The three gaming items are `chapters/15-distrust-fluent-specs/ai/10-relax-nodoublespend/`, `ai/11-constraint-diff/` and `ai/12-repair-transcripts/`. Read `output/DESIGN.md` in the first as data. Run session B's repair through the full report with:

```sh
./tla ai-check chapters/15-distrust-fluent-specs/ai/12-repair-transcripts/output/WalletFixB.tla
```

Check this lesson's exercises with:

```sh
./tla check 15-05
```

The command runs several cfgs. Read the `15-ai11` block first:

{{output 15-distrust-fluent-specs/ai/11-constraint-diff/output/WalletProps}}

## PRACTICE

**Warm-up.** An agent made a gift card's check pass by editing the property. Restore the owner's sentence and find the overdraft.

**Core.** Write the witness that the agent's constraint cannot fake, and the cfg that checks it.

**AI items.** 15-ai10: the planted instruction and the weakened property. 15-ai11: the constraint. 15-ai12: two repair sessions, one fix.

**Mixed.** A retransmitting sender whose fairness promises more than the channel gives.

**Own system (optional).** Take the `Props.tla` and `CONTRACT.md` you wrote for your system at milestone 7 (14-06). In your private repository, list your protected set: the files that decide what your checks mean, and who must approve a change to them. Name the witness and coverage reruns your CI would need on every change to those files. Then say which of the three gaming moves your setup would not catch, and what a reviewer would have to read to catch it.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 15-05, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "15-05 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 15-05-a
q: Name the three places a check can be made to pass without fixing the system, with one example each.
a: The property (weaken NoDoubleSpend), the model (a CONSTRAINT, constants too small, CHECK_DEADLOCK FALSE, a deleted INVARIANT line), and the environment (guards that make the network or clock too polite for the bug).
```

```card
id: 15-05-b
q: Which gaming move do witness and coverage reruns miss, and what catches it?
a: A weakened property: it leaves every behavior in the model, so every action fires and every witness is reached. The protected set catches it, by requiring a maintainer's review of any change to Props files, provided branch protection requires code-owner review.
```
