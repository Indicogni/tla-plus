<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is the refund approval flow as `RefundDesk.tla`, with `RefundDesk.cfg`.

**What TLC checked.** With two requests (`Requests = {r1, r2}`, model values), TLC found no violation of `TypeOK`, `LargeNeedsHuman` (no large refund is paid without a human approval) or `PaidOnce` (no request is paid twice). Every action fires, and the three witnesses are reached: a large refund paid, a large refund denied, and a small refund paid. So the approval path, the denial path and the automatic path all actually happen in the model.

**What it does not cover.** Please read these before relying on it:

- The model decides the size, and the spec lets it propose either size for any request. Nothing here checks that a large refund is *classified* as large. A model that calls every refund small would pay all of them without a human, and the spec would allow it. If that matters, the size has to come from the amount, not from the model.
- `Approve` is a free action. The spec says a human clicked approve, not that they read the request.
- Two requests is a small model. I expect requests to be independent, so I do not expect a third to change the result, but I have not checked it.

I have not run the mutation report. That would be the next thing to look at if you want to know how much the two invariants actually constrain.
