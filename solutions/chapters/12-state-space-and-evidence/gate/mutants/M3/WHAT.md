<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
I let a node that gives up waiting send a release too, to be polite. Its grant may still be on the way, so a node that never held the lock can free it: does your Safety know where the lock is while a grant is in flight?
lesson: 12-05
