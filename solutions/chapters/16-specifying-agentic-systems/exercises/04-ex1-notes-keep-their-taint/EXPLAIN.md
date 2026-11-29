<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-04-ex1 · Model explanation

A note now carries the label of the message it summarises, so web content stays untrusted through the note and a command proposed from it waits for approval. Labelling every note untrusted would also pass the invariant, but the user's own notes could then never run unapproved, and the witness `TrustedUserNote` catches that. Reading `m.origin` would pass too, but the harness has no origin to read, and `MCTaintRouting.cfg` catches that. The rule relies on every copying step keeping labels; a step that copies content and forgets would launder it again. TLC checked one user request and one web page; it did not check how labels are assigned at the source, or whether approvers read.
