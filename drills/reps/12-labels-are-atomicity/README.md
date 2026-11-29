---
id: rep-12
tier: rep
minutes: 10
revisit: 07-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-12 · Labels are atomicity

**Tier:** idiom rep. **Time:** about 10 minutes. AI is allowed for reps, as for Warm-up and Core practice; it will not make you faster at the thing a rep trains, and a rep it makes green by editing a cfg is not done.

Each till runs this code against a shared card:

```python
balance = db.read_balance(card)          # one call to the database
if balance >= price:
    db.write_balance(card, balance - price)   # a second call
```

In PlusCal, everything between two labels is one step: nothing else happens in the middle. The starter has one label for the whole purchase, so it claims the read and the write happen together. The code does not do that.

1. Run `./tla check drills/reps/12-labels-are-atomicity`. All three cfgs pass.
2. Fill gap g1 in `CanteenCard.tla`: add one label so that the algorithm takes the steps the code takes. Change nothing else.
3. Run the check. `./tla` translates the algorithm again. With two tills, `CanteenCard.cfg` must find the card overdrawn. With one till, the course's two checks must pass: `CanteenCard.onetill.cfg` with the meal paid for, and `CanteenCard.declined.cfg`, on a card that cannot pay, with the meal declined. Leave those files as they are.

Deleting the payment would also keep the card in credit; `CanteenCard.onetill.cfg` catches that. Dropping the `if` would overdraw the card even at one till; `CanteenCard.declined.cfg` catches that.

Hints: `drills/HINTS.md`, under "rep-12 hint 1" to "hint 3". The solution is in `solutions/drills/reps/12-labels-are-atomicity/`; open it after you have an answer of your own. If this felt slow, revisit lesson 07-02.

Done when: `./tla check drills/reps/12-labels-are-atomicity` prints "goal met: violation NeverOverdrawn" for `CanteenCard.cfg` and "goal met: pass" for each of the other two cfgs.
