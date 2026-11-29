---
id: 10-05-ex2
tier: core
minutes: 8
lesson: 10-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-05-ex2 · Retry the webhook

**Tier:** core. **Time:** about 8 minutes.

A shop's server tells a partner's server about each order by sending a webhook, an HTTP request, over a network that can lose it. The partner confirms the first request it receives. When the shop's retry timer fires with no confirmation, it sends the request again. The requirement, `Confirmed`: once the order event happens, the partner eventually confirms it.

`Webhook.tla` has three gaps: the loss, the retry, and the fairness.

1. Run `./tla check 10-05-ex2`. `Webhook.cfg` reports `Confirmed` violated by a stutter. `MCWebhook.cfg` reports a coverage gap: `Lose` never fires, because the starter's `Lose` is `FALSE`.
2. Fill gap g1, `Lose`: the network loses the request in flight. Fill gap g2, `Retry`: the timer fires and the shop sends the request again. Each gap's comment says when its action may happen.
3. Fill gap g3, `LiveSpec`. Start with weak fairness on `Deliver` and `Retry`, run it, and read the loop. Then strengthen only what the loop shows you need.
4. Run the check. Both cfgs must pass, with every action firing and the witness `LostRequest` reached.

`MCWebhook.cfg` is the course's check of your work. It allows strong fairness on delivering and on retrying, and nothing on `Lose` or `Fire`: you may not assume the network stops losing requests, or that orders keep coming. It also checks that a request is in flight only after the order event and never once the partner has confirmed (`SendDiscipline`), that only a delivered request confirms (`OnlyDeliveryConfirms`), and that a retry sends a request (`RetrySends`). Leave `MCWebhook.tla` and its cfg as they are.

Next to each fairness conjunct, write the mechanism that keeps the promise and what would break it, in the style of the table in lesson 10-05. Then name one real situation in which your `LiveSpec` is false, and the order is never confirmed.

Hints: `HINTS.md`, under "10-05-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/10-fairness/exercises/05-ex2-retry-the-webhook/`; open it after you have a passing answer of your own.

Done when: `./tla check 10-05-ex2` prints "2 of 2 checks met their expected outcome".
