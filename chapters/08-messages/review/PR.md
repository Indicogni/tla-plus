<!-- UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pull request: order-tracking model

**From:** a teammate on the storefront team

This adds `OrderTracking.tla` and its cfg, so that we can check the storefront's status display before we move the warehouse events onto the new message bus.

What it models: the warehouse sends three status events for an order, in order (packed, shipped, delivered). Each event goes onto the bus, and the storefront shows the customer the event it processed last. `best` is an observer variable that remembers the furthest status the customer has seen, so that `NeverBackwards` can say the display never moves backwards.

How I checked it:

- `TypeOK` and `NeverBackwards` hold in every reachable state.
- Every action fires, including `Finished`.
- The witness `ShowsDelivered` is reached, so a customer really does see "delivered".

One note on the cfg. I added a state constraint, `OneEventInFlight`, so the bus holds at most one event at a time. The warehouse emits events one after another anyway, so this does not remove any interesting behavior, and it keeps the state space small for when we add more statuses.

Ready for review.
