<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Rubric, scored · The webhook relay

`RUBRIC.md` filled in for the worked example, the way you would fill it in for your own system: from the files, a day after writing them, with a prediction first. Where the example falls short of a 3, the reason is written down. Those reasons are as useful to you as the scores.

Like `MEMO.md`, it narrates the course's scenario as if it had happened: the prediction and the calibration show where yours go. `solutions/…` below means `solutions/capstones/your-system/example/`.

**Prediction before scoring:** 17 of 18.

## Part 1: Must-haves

| # | Must-have | Holds? | Evidence |
|---|---|---|---|
| 1 | Every cfg meets its `@expect` | Yes | `./tla check capstones/your-system/example`, each folder under `hand-mutants/`, and `./tla check solutions/capstones/your-system/example` for the post-handoff cfgs |
| 2 | Witnesses need real work; coverage is `all` | Yes | `AllConfirmed` needs every event sent, booked, acked and confirmed. `AckLost` needs an ack dropped after a booking. `ShadowAllDelivered` needs the promise to finish. A relay that does nothing reaches none of them. A relay that does half the job does: `M4`, which never re-acks, reaches both `AllConfirmed` and `AckLost`. That recovery from a lost ack works is shown by `RelayProps.live.cfg` and by `Reack` in the coverage, not by a witness. |
| 3 | Safety, liveness and refinement cfgs | Yes | `RelayProps.cfg`, `RelayProps.live.cfg`, `MCRelay.cfg` and `MCRelay.live.cfg` |
| 4 | Liveness fails without fairness, committed | Yes | `RelayProps.unfair.cfg` expects `property EveryEventConfirmed` |
| 5 | Every property kills a hand mutant | Yes | `PROPERTIES.md`, summary table: `M1` to `M4`, with `M1` and `M4` also killing the refinement's two halves. The `cmp` loop in `README.md` shows that, among the `.tla` modules in each mutant folder, only `Relay.tla` differs from this folder's copy. |
| 6 | Every abstraction and bound named; symmetry argued | Yes | `DECISIONS.md`: Abstractions, The environment, Bounds, Symmetry |
| 7 | Contract complete; a real log accepted | Yes | `CONTRACT.md` and the tightened `solutions/…/CONTRACT.md`; `RelayTrace.cfg` expects `trace-accepted` on run 1 |
| 8 | Memo on one page, three handoff questions answered | Yes | `MEMO.md`, under 600 words by `wc -w` |
| 9 | Private repository | Not applicable | The example is course material. Your system is not. |

## Part 2: The six skills

<!-- lint-allow: number reason=the digits in this table are rubric scores from 0 to 3, not counts -->
| Skill | Score | Evidence | Why not higher |
|---|---|---|---|
| intent | 3 | Every property is over variables (`booked`, `confirmed`), never over `seen` or action names. `RelayPromise` states the promise with no mechanism, and `MCRelay.cfg` checks the refinement. `PROPERTIES.md` lists three requirements that could not be stated. | |
| abstraction | 2 | `DECISIONS.md` lists every abstraction with the bug it could hide, and `Apply` names its mechanism (one transaction). The refinement passes with its shadow witness. | The removed detail with the best argument, the TraceSpec replaying without `Lose`, is argued in a comment in `RelayTrace.tla` but not checked. A 3 needs a check that shows the removal changes nothing claimed. `RestartChangesOnlyHistory` does not count: leaving restarts out was not harmless, it hid the agent's bug (`RelayRestart.volatile.cfg`), and became harmless only once the tightened contract required a durable table. |
| hostile-env | 3 | The network loses, repeats and reorders. Fairness is only on the relay's own actions, and `RelayWeakFair.cfg` shows why the receives need `SF`. After the handoff the restart exclusion was revisited: `solutions/…/RelayRestart.volatile.cfg` shows the agent's in-memory table books twice, and `DECISIONS.md` says that the durable `RelayRestart.cfg` and `RelayRestart.live.cfg` pass by construction. The memo names the likeliest failure no check here would turn red: booking and dedup record in two transactions in the same store, with a crash between them. | |
| evidence | 2 | Every passing cfg has real witnesses and full coverage. `DECISIONS.md` has a claim sentence per cfg and a "What is not verified" list. Bounds come with an independence argument. Symmetry is used for safety only. | Fairness was weakened as a whole (`RelayProps.unfair.cfg`, `RelayWeakFair.cfg`), never one conjunct at a time. Dropping `WF_vars(Send(e))` alone, for instance, has no cfg, so the claim that the retry timer matters rests on reasoning. |
| counterexamples | 3 | `DECISIONS.md` classifies every failure met. Run 2 was read to its first divergence and explained in the code's terms: an in-memory dedup table emptied by a restart. The memo shows that the rejection comes from the spec, not from the property the agent wanted to loosen. | |
| acceptance | 3 | `CONTRACT.md` has every section, names the files an implementer may not change, and checks them with `git diff --exit-code` against the tag made at handoff (a tag of the scenario; the course repository has none). The handoff was done; the memo separates what the spec caught (by reading, then by the trace) from what it could not. The tightened contract, `solutions/…/CONTRACT.md`, takes the logs from the owner's own runs, and is committed with a check that rejects the drift (`RelayRestartTrace.cfg`) and one that accepts a correct build (`RelayRestartTrace.durable.cfg`). One line of level 2, a log from the owner's own run, is not applicable here, like must-have 9: the course ran no build. Your capstone needs that log. | |

**Total: 16 of 18.** Every must-have holds and no skill is below 2, so the capstone is done.

## Calibration

Predicted 17, scored 16. The miss was on evidence: it is easy to remember "we checked fairness" and forget that the check removed all of it at once. Reading the cfgs, not remembering them, is what moved the score.

## What I would do with another day

- Add `RelayProps.nosend.cfg`: `FairSpec` without the `Send` conjunct, expecting `EveryEventConfirmed` to fail. That would move evidence to 3.
- Commit evidence for the `Lose`-free replay: a second TraceSpec that lets the network drop messages between entries, and cfgs showing it accepts run 1 and rejects run 2 at the same entry. That would move abstraction to 3.
- Model a shop restart, the exclusion the memo still leaves open.
