<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-03-ex2 · Model explanation

My `Serve` charges unless `ServiceDedupes` holds and the key is already in `seen`, so the constant decides the service's behavior and each cfg fixes one world. With deduplication, a retry after a timeout carries the same key and charges nothing; without it, the retry charges again, and TLC shows a short trace. The pair shows that at-most-once here is a property of the agent and the service together; the agent alone cannot provide it while it retries. TLC did not check whether a real provider deduplicates, for how long it keeps keys, or crashes on either side.
