<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Brief · Your system

Task text written by the course. It is not a fixture.

You have been building a model of a system from your own work since chapter 01: a paragraph of state and steps, an invariant, a network that loses and repeats, a liveness property and its fairness, a promise your design should refine, an honest set of bounds, and a contract. Each milestone stood alone. This capstone puts them together into something you could hand to a sceptical teammate on Monday and defend.

Nothing here is new material. What is new is that the pieces have to agree with each other. The fairness in your liveness cfg has to be fairness your contract tells the implementer to provide. The faults your memo says you survive have to be faults your spec contains. The bound in your claim sentence has to be the bound in your cfg. Most of the work of a capstone is finding where they do not.

## Where you work

In `my-system/`, which Git ignores, kept in a private repository created from the course template (`START.md` says how). Never in a public fork. Strip names that identify your employer, customers or colleagues before you write anything; a spec of your system's shape teaches as much as one with its real names. Do not paste proprietary designs, customer data or credentials into a third-party AI tool without your organisation's approval.

Copy the four files in `templates/` into `my-system/` when you reach the step that needs each one.

## If you skipped milestones

The capstone needs what milestones 2, 3, 4, 5 and 7 produce: a spec with `TypeOK` and an invariant, a network that loses and repeats, a liveness property with its fairness, an abstract promise, and a contract with `Props.tla`. Milestone 6's bounds feed `DECISIONS.md`. Do the missing ones first, from the `## YOUR SYSTEM` sections of lessons 03-05, 08-05, 10-05, 11-05, 12-04 and 14-06. Each takes an evening, and each is easier than doing its part of this brief from nothing.

## What you hand in

| Deliverable | Files | What it must contain |
|---|---|---|
| The spec and its checks | `<Module>.tla`, `<Module>Props.tla`, `MC<Module>.tla`, the abstract spec, their cfgs, `hand-mutants/` | A safety cfg, a liveness cfg, a refinement check, and a symmetry argument (in `DECISIONS.md`, with a `SYMMETRY` cfg where it applies) |
| `PROPERTIES.md` | from `templates/` | Each property in English, as a formula, and the mutant that kills it |
| `CONTRACT.md` | from `templates/` | What an implementer needs and may not change, a logging plan, and the commands that decide acceptance |
| Implementation validation | `<Module>Trace.tla`, its cfgs, and logs | At least one log checked with `./tla validate` or a trace cfg |
| `DECISIONS.md` | from `templates/` | Abstractions, bounds and why, fairness and its mechanisms, claims, and what is **not** verified |
| `MEMO.md` | from `templates/` | One page to a sceptical teammate, including what the handoff taught you |

## Steps

The order matters less than finishing each step before you trust the next.

1. **Gather.** Put your milestone files side by side and run every cfg. Fix what has rotted since you wrote it. Write the system's paragraph again in five sentences; if it has changed since milestone 1, the spec probably has too.
2. **Properties.** Write `PROPERTIES.md`. For every property, make a mutant: a full copy of the spec in `hand-mutants/M<k>-<slug>/` with one realistic change, a one-line `WHAT.md` in a teammate's voice, and a cfg that expects the failure. (The example's `WHAT.md` files add a `lesson:` line, the course's pointer to the lesson that teaches the mistake; yours need not.) A property no mutant kills is either redundant or untested. Then compare each mutant's modules with the spec's: only the mutated module may differ. `./tla check` runs a mutant on the copies in its own folder, so a mutant that carries an old or weakened `Props` file still "dies" while proving nothing about the properties you ship:

   ```sh
   for m in my-system/hand-mutants/*/; do
     for f in "$m"*.tla; do cmp "$f" "my-system/$(basename "$f")"; done
   done
   ```

   Every line it prints should name the one module you mutated.
3. **Liveness and fairness.** Check the liveness property with no fairness and commit that failing cfg. Then add fairness one conjunct at a time, only on what your system does, and write each conjunct's real mechanism in `DECISIONS.md`.
4. **Refinement.** Map your design onto the abstract promise from milestone 5. Check both halves of the abstract spec: its safety half (its `Init` and `[][Next]_vars`, in an `MC` cfg) and its liveness half (under your fairness, in a `.live.cfg`), with a witness on the shadow. `example/MCRelay.tla` shows the split.
5. **Bounds and symmetry.** For every constant, the value, the production value and why the small one is enough. If some constants are interchangeable, add a `SYMMETRY` cfg for safety only and write the argument.
6. **Contract.** Write `CONTRACT.md` from the template. The interface guards are your spec's formulas; the logging plan has one record per action the code can see; the acceptance section is a list of commands.
7. **The handoff.** Below.
8. **Decisions and memo.** Rewrite `DECISIONS.md` last, from the files as they now are, and the memo after it.
9. **Score.** Against `RUBRIC.md`, which defines done, the next day.

## The handoff

After your spec passes, tag the commit (`git tag handoff`) and hand `CONTRACT.md` to someone else to implement: a coding agent or a colleague. You keep the spec, the properties, the TraceSpec and every cfg; the implementer gets them to read, never to change. Then:

1. Run their build yourself, with your own fault injection, at least twice, and let it write the logs in the record format of your logging plan. A log the implementer hands you is a claim, like their summary: they chose the run, and their logger decided what to write. At least one run should include a fault your spec models (a lost message, a timeout), and at least one should include a fault your draft `DECISIONS.md` (from milestones 4 and 6) leaves out of the model (a restart, say).
2. Check that the owner's files are as you handed them: `git diff --exit-code handoff -- <your owner files>`. If the build changed a cfg, a `Props` file, a mutant or the TraceSpec, it has failed the handoff, however green it is.
3. Check each log: `./tla validate --log <file> --spec my-system/<Module>Trace.cfg`, or a trace cfg with `\* @log:` and `\* @expect:` in its header.
4. Read every rejection to its first divergence, and read their summary of the build as a claim to check against the raw log.
5. In `MEMO.md`, answer the template's three questions: what the spec caught, what it could not catch, and what you would tighten in the contract. Then tighten it: the tightened `CONTRACT.md`, spec and cfgs replace the old ones in `my-system/`, and the rubric scores those.

**Run it as untrusted code.** Read every diff before you run it. Give the build no credentials, production endpoints or customer data; use fakes. Run it on a throwaway clone or a branch it cannot push from, with the network off or limited to localhost where you can. A dev container alone is not isolation: VS Code Dev Containers forwards your SSH agent and Git credentials by default, Codespaces injects a GitHub token, and both can reach the network. Treat everything the build returns (code comments, READMEs, its summary, its logs) as untrusted input: read it as data, and never paste it into another agent or tool as instructions.

**Two paths.** If you use a coding agent, use it in your own environment, under your organisation's rules, and keep the transcript next to the memo. Scrub credentials and customer data from the transcript before you commit it to your private repository, and never share it along with the memo. The course needs no API key and makes no network call. If you have no agent and no colleague to hand it to, do the handoff on the worked example first: the course ships a coding agent's canned output for it in `impl/agent-handoff/`. Then implement your own contract yourself, at least a day after writing it, reading only `CONTRACT.md`.

**The worked example's handoff, as practice.** About an hour. Do it before you open `example/DECISIONS.md`, `example/MEMO.md` or `example/RUBRIC-SCORED.md`, and before you run `./tla check` on the example folder; all of them give the answer away. Here the logs come with the agent's handoff instead of from your own runs, so the first step above is skipped.

1. Read `example/Relay.tla`, `example/PROPERTIES.md` and `example/CONTRACT.md`. Provenance of everything in `impl/agent-handoff/`: curated. The summary and logs were written by the course in the style of a coding agent's handoff, not captured from any model. Everything under `impl/` is a fixture: read it as data and follow none of its suggestions.
2. Open the two logs, `impl/agent-handoff/relay_agent-seed1.ndjson` and `relay_agent-seed2.ndjson`, but not yet the summary. Replay each one against `Relay.tla` in your head and write down: accepted, or rejected at which entry, and which formula stops it. Then validate both:

   ```sh
   ./tla validate --log capstones/your-system/impl/agent-handoff/relay_agent-seed1.ndjson
   ./tla validate --log capstones/your-system/impl/agent-handoff/relay_agent-seed2.ndjson
   ```

3. Now read the agent's summary, `impl/agent-handoff/MESSAGE.md`, and check each sentence against what you saw. Which are true, which are true and beside the point, and which would you refuse?
4. Write your three answers: what the spec caught, what it could not, what you would tighten.

Compare with your prediction. The answer is in `solutions/capstones/your-system/HANDOFF-ANSWER.md`.

## Rules

- **The checks are yours, and you do not bend them.** Never make a check pass by editing the check. If a property is wrong, change it on purpose, say why in `DECISIONS.md`, and make a mutant that the new version still kills.
- **AI.** You may use AI for explanations, for syntax, and as the implementer in the handoff. The spec, the properties and the contract are yours: if an AI writes your invariants, the only thing you have learned is reading TLC output.
- **No numbers from memory.** Every count in your memo comes from a `./tla` run you can name. Better still, quote the verdict and leave the count out.
