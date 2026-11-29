<!-- UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pull request: stock reservation, no more stuck orders

**From:** a teammate on the order-fulfilment team

Last month an order sat "reserving" for six hours because the commit coordinator was slow, and the stock in two warehouses was held the whole time. This adds `StockReservation.tla`, our two-phase commit for reservations, with one change from the textbook version: a warehouse that has held stock for too long releases it (`GiveUp`). A slow coordinator can no longer tie up stock.

How I checked it:

- `TypeOK` and `Consistent` hold in every reachable state.
- Deadlock checking is on, and there is no deadlock: an order always settles.
- Coverage is complete, and both witnesses are reached: an order that goes through everywhere, and a held reservation released after an abort.

I ran it with one warehouse. The logic is per warehouse, so more warehouses only make the run slower without exercising anything new.

Follow-up: the same timeout for the payment hold.
