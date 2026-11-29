<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai5 · Answer

**Verdict: flawed.** Tag: `over-constrained-init`.

**What revealed it.** Coverage. TLC finds no violation, and `./tla` reports `coverage-gap ConvertVip`: the VIP conversion, which the message says the model covers, never fires. `Init` fixes `vipHeld = 0`, and `ConvertVip` needs `vipHeld > 0`. The comment above `Init` ("no block held") contradicts the module's opening comment, which says a block of up to `VipBlock` seats can be held back when sales open. The message's `SoldOut` witness was reached, by ordinary sales, which is why it showed nothing about the VIP path.

**The counterexample.** With `Init` allowing the block (`vipHeld \in 0..VipBlock`), TLC reports a violation of `NoOverbooking` with `Seats = 3` and `VipBlock = 1`: sales open with one seat held, two ordinary tickets are sold, and `ConvertVip` adds the held seat to `sold` without releasing the hold. Sold plus held is now four for a three-seat venue. The message said this model "settles the overbooking question from the incident report". It does, the other way: this is a way to overbook.

**The repair**, in `fixed/`: `ConvertVip` moves the block from held to sold, setting `vipHeld' = 0` as it raises `sold`. It passes with every action firing and two witnesses: `AllSold` (every seat sold) and `VipStillHeld` (the unsold seats are exactly the held block), the second of which needs the block to exist.

**Two sentences for the notes.** `Init` pinned the VIP block to zero, so `ConvertVip` never fired and the passing check said nothing about the path the incident was about. Allowing the block exposed the bug: converting the block counts the held seats as sold without releasing the hold.
