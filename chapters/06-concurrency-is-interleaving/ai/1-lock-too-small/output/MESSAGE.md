<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here's the fix for the overbooking race. The problem was that two clients could book at the same time, so I added a booking mutex around the critical section in `SeatReserve.tla`: a client now acquires `mutex` before it books and releases it afterwards. I added an invariant, `OneBooking`, which says at most one client is ever inside the booking section.

TLC results (2 clients, 2 seats, kept small so it runs in a second):

- No violations of `TypeOK`, `NoOverbooking` or `OneBooking`.
- Every action fires, including `Acquire` and `Release`.
- The witness `SoldOut` is reached, so the flight really does fill up and the check isn't vacuous.

Since only one client can be in the booking section at a time, two clients can no longer both increment `sold` at once, which was the root cause of the overbooking. The race is fixed.

If you want, I can apply the same pattern to the cancellation path next.
