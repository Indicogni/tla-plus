<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is the seat counter for one show, in `SeatCounter.tla` and `SeatCounter.cfg`.

The model covers ordinary sales, cancellations and the VIP block. A block of up to `VipBlock` seats can be held back when sales open; ordinary tickets are sold only from the unheld seats, and the VIP group converts its block into sold seats in one step with `ConvertVip`.

TLC results with `Seats = 3` and `VipBlock = 1`:

- No violation of `TypeOK` or `NoOverbooking` (sold plus held seats never exceed the venue).
- The witness `SoldOut` is reached, so the show really can sell out.

That settles the overbooking question from the incident report: the counter cannot sell more seats than the venue has.
