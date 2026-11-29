<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
I dropped the "lock is free" check from Grant to save a round trip. Now the server can point at a new node while the old holder still has the lock: what does your Safety say about a holder the server no longer names?
lesson: 12-05
