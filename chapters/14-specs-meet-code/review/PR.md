<!-- UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pull request: trace validation for checkout

**From:** a teammate on the payments team

This adds `CartTrace.tla` and `CartTrace.cfg`, so CI can replay the checkout service's logs against `Cart.tla`, the cart spec we agreed on last sprint.

The service already logs one line per event: `add`, `remove`, and `checkout` with the total it charged. Each matcher is the spec's own action (`C!Add`, `C!Remove`, `C!Checkout`), so the replay cannot be looser than the spec, and `MatchCheckout` pins `charged` to the logged total, so a wrong charge cannot slip through.

How I checked it:

- Tuesday's session log (`logs/tuesday.ndjson`) replays as `trace-accepted`, all six entries matched.
- `TypeOK` holds on every state of the replay.
- `CHECK_DEADLOCK FALSE` is there for the usual TraceSpec reason, with the comment.

Next, I'll wire it into the nightly job so every logged session gets replayed.
