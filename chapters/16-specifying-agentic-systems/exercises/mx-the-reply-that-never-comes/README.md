---
id: 16-mx
tier: mixed
minutes: 20
lesson: 16-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-mx · The reply that never comes

**Tier:** mixed. **Time:** about 20 minutes.

An agent calls a remote lookup tool over a network that can lose the request or the reply. Asking twice is harmless: the tool has no side effects. The requirement is `EventuallyAnswered`: the agent eventually has its reply. The constant `ToolUp` says whether the tool's server is running.

1. Run `./tla check 16-mx` and read the trace. What can the agent do after a loss?
2. Fill gap g1 in `ToolChannel.tla`: with nothing on the wire and no answer yet, the agent sends the request again.
3. Run it. Read the lasso before you change anything else.
4. Fill gap g2: the behavior spec, with fairness on the actions that must keep happening for the agent to get its answer despite loss. Use as little as you can defend, and say for each fairness condition what real mechanism it stands for.
5. The check also runs two course cfgs. Leave both as they are. `ToolChannel.down.cfg` checks your fairness in a world where the tool's server is down (`ToolUp = FALSE`): no fairness about the network or the agent can produce a reply there, so `EventuallyAnswered` must still be violated. A `Spec` that demands the answer outright, such as one ending in `/\ <>answered`, leaves that world with no behaviors and passes, so it misses the goal. `MCToolChannel.cfg` checks that your `Spec` still allows a fair behavior that loses a message and is answered; a `Spec` that assumes the network eventually stops losing misses that goal.

Hints: `HINTS.md`, under "16-mx hint 1" to "hint 3". The solution is in `solutions/chapters/16-specifying-agentic-systems/exercises/mx-the-reply-that-never-comes/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

All three cfgs must meet their goals: "goal met: pass" for `ToolChannel.cfg`, "goal met: property EventuallyAnswered" for `ToolChannel.down.cfg`, and "goal met: property NoFairAnswerAfterLoss" for `MCToolChannel.cfg`.

Done when: `./tla check 16-mx` prints "goal met: pass".
