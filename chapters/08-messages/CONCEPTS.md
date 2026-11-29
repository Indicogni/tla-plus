<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 08 · Messages in a world that loses them

A recap of each lesson in plain words, for when you come back later. It is not a replacement for the lessons: they have the predictions, the runs and the derivations. The messages quoted here are the real ones, from the course's generated output on the pinned tools.

## 08-01 · The network is a set

**The idea.** Model the network as one variable: the set of messages in flight. Sending adds an element, `msgs' = msgs \cup {m}`. Receiving picks any element, with a parameterised action such as `Apply(v)` guarded by `v \in msgs`, and `Next` quantifies over the possible values: `\E v \in 1..N : Apply(v)`. A set has no order, so the spec allows every order of arrival. Nobody writes a reorder action; reordering is not forbidden, and TLC explores everything that is not forbidden.

That makes every protocol you write this way face every arrival order. A design that depends on order fails, and the trace shows the order that breaks it. In `ConfigPush`, the replica applied whatever arrived, and TLC found the run in which version 2 overtakes version 1 and the replica ends on version 1.

The fix belongs where the knowledge is. The network cannot be told to behave, but a receiver can compare: a version older than the one held is stale, so it is taken out of the network and dropped. Real systems do this with version numbers, sequence numbers or timestamps from one clock, and each comes with an assumption about who assigns them.

A witness such as `TwoInFlight` matters here. A network that never holds two messages at once cannot reorder them, so a pass without that witness says nothing about reordering.

**A worked example (not from the exercises).** A thermostat sends "set to 19" and then "set to 21" to a boiler controller over a set network. If the controller applies whatever arrives, it can end at 19. If each command carries a sequence number and the controller ignores lower numbers, it ends at 21 whatever the order.

**Real mistakes.**

- *Reading the spec as a pipe.* The service sent version 1 first, so it arrives first. TLC disagrees: "invariant FinalIsLatest violated", with a trace in which the newer version is applied first.
- *A send that replaces instead of adds.* `msgs' = {m}` throws away whatever was in flight: a network that silently loses the older message. The witness check catches it, because `TwoInFlight` can no longer be reached.
- *A send that forgets the network.* The receiver never runs: "expected outcome met: coverage-gap Apply" is the starter of the Warm-up.

**Read more.** The early chapters of Lamport's [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html), free to download from that page, specify an asynchronous interface and a first-in, first-out channel in the same "what may happen, not how" style. For a published spec that keeps every message ever sent in one set, as this chapter does, see the Paxos specification in the [tlaplus/Examples repository](https://github.com/tlaplus/Examples).

## 08-02 · Loss and duplication for free

**The idea.** Whether a channel duplicates is decided by one line: does the receive step take the message out of the set? If it leaves it, nothing forbids receiving it again, and duplicates are part of the spec. That is how a real network looks from the receiving end: resends, redeliveries after a crash and retries on another node all arrive as "the same message again".

Loss needs no line at all. A message that sits in the set and is never taken is, to the sender and the receiver, a lost message. Take any behavior with an explicit `Lose` step, delete the step and keep the message in the set: the endpoints' variables are the same in every state. So an invariant about the endpoints cannot fail with `Lose` unless it already fails without it. For safety properties about the endpoints, loss is free. This holds as long as no step needs a message to be absent, which is why the chapter models timeouts as steps that may happen at any moment.

It stops being free under fairness (chapter 10). "Must the message eventually arrive?" is not an invariant. Without fairness, no: the message may sit in the set forever. With weak fairness on delivering each message, yes, and then a lossy network needs an explicit `Lose`. Fairness on "some delivery" is not enough when delivered messages stay in the set or new ones keep arriving: one message can then wait forever while others are taken. `FairLink` and `LossyFairLink`, with one message each, show all three cases.

**A worked example.** A doorbell sends "ring" to a chime, and the chime's receive step leaves the message in the set. With no other change, the chime may ring twice for one press. If the chime has to ring once per press, presses need IDs and the chime must remember which ones it rang for.

**Real mistakes.**

- *Expecting faults only where an action says so.* The ledger leaves the top-up in the set, and TLC reports "invariant NoDoubleCredit violated" after one send and two credits.
- *Writing `Lose` to test loss.* It adds states, never a violation of an invariant about the endpoints alone. A requirement guarded by "nothing in flight", like `FinalIsLatest`, is different: a lost message keeps the guard false, and only an explicit `Lose` lets the guard become true.
- *Adding fairness and forgetting loss.* Under weak fairness on each message's delivery, a message that stays in the set must be delivered: your network has become reliable without anyone deciding so. Without fairness, TLC shows the free loss itself: "temporal property Arrives violated", with a trace that ends by stuttering forever.

**Read more.** Fairness and the liveness properties it supports are in [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html), in its chapter on liveness and fairness; this course reaches them in chapters 09 and 10.

## 08-03 · Queues versus sets

**The idea.** The container you choose for a network decides what the network can do.

- A **set** reorders, and duplicates or loses as described in 08-02. It cannot hold two equal elements: sending `"ping"` twice before either is received leaves one `"ping"` in flight.
- A **bag** (module Bags) remembers how many copies of each element it holds: `(+)` adds copies, `(-)` removes them, `CopiesIn` and `BagCardinality` count them.
- A **sequence read from the front** (`Head`, `Tail`) keeps order and keeps copies apart. It loses or duplicates only with an explicit action.
- A **sequence read at any position** reorders like a set. A sequence is not a promise of order; reading from the front is.

Start with a set and give messages identities, so that the set never merges two you care about. Use a bag when equal messages must count separately and cannot carry IDs. Use a queue only when the real transport keeps order, and write down the mechanism (one connection, one partition). A queue for a network that reorders makes TLC check a world you do not live in.

**A worked example.** A ticket scanner sends "admit" for every scan, all equal. Over a set, two quick scans can become one admission. Over a bag, the gate opens twice. If each scan carries the ticket's ID, a set works and also stops one ticket being admitted twice.

**Real mistakes.**

- *Expecting a set to hold copies.* `PingSet`'s second send changes nothing: "invariant NoVanishing violated", right after the second send.
- *Calling a sequence a queue.* A teammate's replica takes any position, and `FinalIsLatest` fails exactly as it did over a set.
- *Removing all copies.* `msgs' = EmptyBag` in a receive step removes every copy at once, and `NoVanishing` catches it as soon as two pings were in flight.

**Read more.** The standard module Bags, with `(+)`, `(-)` and `CopiesIn`, is defined in [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html), in its chapter on the standard modules.

## 08-04 · Alternating bit

**The idea.** Stop-and-wait over a channel that loses and duplicates: send message k, resend until an acknowledgement comes back, then move on. The receiver must tell new data from a copy, and the alternating bit does it with one bit per message, flipped for every new message. It is enough when both channels, data and acks, keep order and duplicate only in place (a copy sits right behind its original). While the sender is on message k, the data channel can hold only copies of k and of k − 1, because everything older left the queue in front of them. Two candidates, two bits. The ack channel is the same: the sender only ever sees acks for k − 1 and k.

Over a network that reorders, an arbitrarily old copy can arrive at any time. After messages 1 and 2, the receiver expects bit 0 again, and a copy of message 1 with bit 0 is still in the set. The receiver delivers it as new data. The protocol did not change; its environment did.

The repair is a sequence number on every message and every acknowledgement. The receiver delivers only the next number it needs, the sender moves on only for an acknowledgement of its current number, and stale copies of either are harmless. It costs a counter instead of a bit, and the counter must not wrap while old copies can still arrive.

**A worked example.** A sensor sends readings tagged 0, 1, 0, 1 over one serial cable, and repeats each until the logger echoes its tag. The cable cannot reorder, so a repeated tag is always a resend. Over a network that can delay a packet for minutes, a late copy of reading 1, tagged 0, looks like reading 3. Numbering the readings fixes it.

**Real mistakes.**

- *Trusting the bit over a set network.* "invariant InOrder violated", with a trace that ends with the first message delivered twice.
- *Moving on without flipping the bit.* The sender gets ahead of the receiver: "invariant NoSkip violated".
- *Repairing only the receiver.* The sender then compares acknowledgement numbers with its bit and never moves past message 1.

**Read more.** K. A. Bartlett, R. A. Scantlebury and P. T. Wilkinson, "A note on reliable full-duplex transmission over half-duplex links", *Communications of the ACM* 12(5), 1969, introduced the protocol.

## 08-05 · Idempotent retries

**The idea.** An operation is *idempotent* when doing it twice has the same effect as doing it once. On a network, a client that hears nothing cannot tell a lost request from a lost reply, so its only safe move is to retry in a way the server recognises as the same request, and only if the server keeps the key for as long as a retry can arrive and records it in the same atomic step as the work. That is what an idempotency key is for: the server performs the operation once per key and answers every repeat with the old result.

The key must name the operation, not the attempt. A client that generates a new key inside its retry loop turns every retry into a new payment: the server's deduplication works as written and the customer pays twice. With one key per payment, a retry puts the same record into a set network that already holds it, and a retry and a network duplicate become the same thing.

The same shape appears in the TaskBoard: "give me a task" is not idempotent, so a claim that arrives twice can get a second task. The board must assign a task only to a worker that has none, and let the grant already in the network answer the repeat.

TLC checks only the atomicity you wrote. In `PaymentRetry`, charging and recording the key are one step. A real server that charges, crashes, and only then would have recorded the key, charges again on the retry. Finding that window needs a model with the two steps split and a crash between them.

**A worked example.** A "mark as read" request is idempotent: doing it twice leaves the message read. "Increment the unread counter" is not. Over a network that duplicates, send the first kind, or give the second a request ID.

**Real mistakes.**

- *A key per attempt.* "invariant NoDoubleCharge violated": two tries, two keys, two charges.
- *One key for everything.* The second order is never charged but its client sees a reply: `PaidMeansCharged` fails.
- *A non-idempotent claim.* "invariant NoOrphan violated": the board assigns one worker two tasks.

**Read more.** Pat Helland, "Idempotence Is Not a Medical Condition", *ACM Queue* 10(4), 2012, explains why messaging systems retry and why receivers must make repeats harmless. In this course, the agent-orchestrator capstone applies the same idea to tool calls with retries and idempotency keys.
