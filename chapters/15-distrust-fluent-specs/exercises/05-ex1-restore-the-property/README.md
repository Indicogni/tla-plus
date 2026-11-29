---
id: 15-05-ex1
tier: warm-up
minutes: 5
lesson: 15-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-05-ex1 · Restore the property

**Tier:** warm-up. **Time:** about 5 minutes.

A gift card is used at two tills at once. The owner's sentence: **the card is never overdrawn.** The check was failing, and an agent made it pass by editing `GiftCardProps.tla`. Its version sits in gap g1, with a commit message that said "allow for in-flight debits".

1. Run `./tla check 15-05-ex1`. Both cfgs pass.
2. Read gap g1 in `GiftCardProps.tla` against the owner's sentence. What does the agent's version allow that the sentence does not?
3. Fill gap g1 with the owner's sentence as a state predicate. Run the check and read the trace: which interleaving of the two tills overdraws the card?
4. `MCGiftCard.cfg` checks your property on a card service that checks and debits in one step. That card is never overdrawn, so your property must pass there. Leave `MCGiftCard.tla` and `MCGiftCard.cfg` as they are.

The goal is the counterexample. The repair belongs in `GiftCard.tla`, not in the property: you met the same race in chapter 06.

Hints: `HINTS.md`, under "15-05-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/15-distrust-fluent-specs/exercises/05-ex1-restore-the-property/`; open it after you have an answer of your own.

Both cfgs must meet their goals: "goal met: violation NoOverdraft" for `GiftCardProps.cfg`, and "goal met: pass" for `MCGiftCard.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 15-05-ex1` prints "goal met: violation NoOverdraft".
