<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is a token-bucket rate limiter in `RateLimiter.tla`, with `RateLimiter.cfg`.

- `Serve` takes one token per request and is enabled only while a token is left.
- `Refill` adds one token and saturates at `Capacity` using `Min`, so the bucket can never overflow.
- `MaxRefills` bounds the number of refills, which keeps the state space finite for TLC.
- `Stop` marks the end of the bounded model, so TLC will not report the empty, fully refilled bucket as a deadlock.

The safety property `RateRespected` says the limiter never serves more than its initial burst plus one request per refill. The witness `Exhausted` shows that the bucket can really be drained after every refill is spent.

With `Capacity = 2` and `MaxRefills = 2` the model is small enough to check in under a second, and it should come back clean. If you need a sliding-window limiter instead, I can write that as a second module.
