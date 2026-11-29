<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 05 · Just enough set theory

Three hints per exercise, review, AI item and gate. Open one at a time, and try again after each. Hint 3 is nearly the answer but never the whole formula. A gate passed with hint 3 open counts as "passed with help".

Each lesson also has "check your explanation": a good answer and a weak answer to its EXPLAIN IT prompts, with a line on why the weak one is weak. You grade your own notes; nobody else does.

### 05-01-ex1 hint 1

`Taken` is a set of seats, so it starts with `{s \in Seats : ...}`. After the colon goes the condition a seat must meet to be kept.

### 05-01-ex1 hint 2

A seat is taken when some guest holds it. "Some guest" is a quantifier, and "holds it" is membership of a pair in `bookings`.

### 05-01-ex1 hint 3

Keep each seat `s` for which there exists a guest `g` in `Guests` such that the pair of `s` and `g` is in `bookings`. Use `\E` inside the filter.

### 05-01-ex2 hint 1

Look at the guard already in `Book`: "nobody holds this seat". The new guard is its mirror image: "this guest holds no seat". It goes in `Book` as one more conjunct.

### 05-01-ex2 hint 2

For the guard, quantify over `Seats` and ask whether the pair of that seat and `g` is in `bookings`. For the invariant, copy the shape of `NoDoubleBooking` and swap what is fixed and what varies.

### 05-01-ex2 hint 3

The invariant says: for every guest `g`, and every two seats `s` and `t`, if both pairs with `g` are in `bookings`, then `s` and `t` are the same seat. The guard is a negated `\E` over seats.

### 05-02-ex1 hint 1

TLC's error points at `seat'[s]`. When TLC evaluates `Book`, it has not yet decided what `seat'` is, so it cannot look inside it.

### 05-02-ex1 hint 2

An action must say what the whole new value of `seat` is. `Cancel`, below, does that for freeing a seat.

### 05-02-ex1 hint 3

Write `seat'` equal to an `EXCEPT` expression on `seat` that changes the entry for `s` to `g`, the same shape as `Cancel` with `g` in place of `Free`.

### 05-02-ex2 hint 1

The starter's `TypeOK` and `Init` still describe one chart over `Seats`, but `OneSeatPerShow` asks it about `<<matinee, aisle>>`. Every place that builds or reads the chart has to agree on the new domain, `Shows \X Seats`. `Cancel` already does.

### 05-02-ex2 hint 2

`TypeOK` is a function set whose domain is the set of pairs. `Init` builds one function over that set with `|->`, binding one name to a whole pair. In `Book`, every `seat[s]` becomes `seat[sh, s]`, and the update names one pair, as in `Cancel`.

### 05-02-ex2 hint 3

All three gaps use the domain `Shows \X Seats`: a function set in `TypeOK`, a function built with `|->` in `Init`. `Book(sh, s, g)` has the same two guards as before, each now asking about show `sh`, and an update shaped like `Cancel`'s.

### 05-03-ex1 hint 1

TLC's message says it tried to look inside a record as if it were a set. `Seq(Entry)` needs `Entry` to be a set.

### 05-03-ex1 hint 2

`[f |-> S]` is one record. `[f : S]` is the set of all records whose field `f` holds an element of `S`.

### 05-03-ex1 hint 3

Keep the starter's field names and sets of values. Only the symbol between each field and its set changes: which of the two spellings builds a set of records?

### 05-03-ex2 hint 1

Read the record in the log: which rights did the guest receive, and what did they hold before? The rule is about what `v` holds after the share. Then look at the last two witnesses: which shares must still be allowed?

### 05-03-ex2 hint 2

After the share, `v` holds `access[v] \cup R`. The share is fine unless that set contains write and not read.

### 05-03-ex2 hint 3

Add one guard: if write is in `R`, then read must be in `R` or already in `access[v]`. Use `=>`, and `\in` on the union.

### 05-03-ex3 hint 1

`Init` names a specific starting queue, not the set of all queues. Which queue does the gate open with? For the cfg, look at the witness comment in the module.

### 05-03-ex3 hint 2

The passengers in the queue are `{queue[i] : i \in 1..Len(queue)}`. `Join` appends; `Board` uses `Head` and `Tail`. Both invariants quantify over the positions `1..Len(queue)`.

### 05-03-ex3 hint 3

`Join(p)` needs three guards (not queueing, not boarded, room) and leaves `boarded` unchanged. `Board` needs a nonempty queue. `NoDuplicates` compares two different positions; `BoardedLeftQueue` checks every position against `boarded`. The cfg names three invariants and turns deadlock checking off, with a comment saying why stopping is the design here and which stop the switch would also hide.

### 05-04-ex1 hint 1

The `THEN` branch handles the empty set. The `ELSE` branch must do some real counting.

### 05-04-ex1 hint 2

Name one bin of `S` with `LET` and `CHOOSE`. Then the total is that bin's units plus the total of the rest.

### 05-04-ex1 hint 3

Use `LET` to name a bin `b` chosen from `S` with the condition `TRUE`. After `IN`, add `qty[b]` to a recursive call of `Total` on the set `S` with `b` removed, written with `\`.

### 05-04-ex2 hint 1

The starter passes because `CHOOSE` always picks the same size. Which offer sizes did TLC explore? Lesson 05-04 shows how to let every size happen.

### 05-04-ex2 hint 2

Put `\E n \in 1..MaxDelivery :` over the action, then use `LET` to name the number of units the bin takes. It is all `n` when they fit, otherwise the room left, `Cap - qty[b]`.

### 05-04-ex2 hint 3

Under `\E n`, name `fits` with `LET` and an `IF ... THEN ... ELSE`. Keep the guard that the bin has room for at least one unit. Add `fits` to the bin and to the ledger, set `last` to `n`, and set `back` to the difference between the offer and what fit.

### 05-05-ex1 hint 1

The module's comment on `Free` says what the constants must satisfy. Turn that comment into a formula.

### 05-05-ex1 hint 2

An `ASSUME` mentions only constants. The relation you need is "is not an element of".

### 05-05-ex1 hint 3

In place of `TRUE`: the constant that marks a free seat, then the TLA+ operator read "is not an element of", then the set of guests.

### 05-05-ex2 hint 1

The error is in `Receive`, but `Receive` only compares. Look at the trace's last step: which action wrote a value that is not a number? Then ask why the teammate's `TypeOK` did not object to it.

### 05-05-ex2 hint 2

`DOMAIN qty = Bins` says every bin has an entry, and a string is an entry. A `TypeOK` that says what a bin holds is a function set: every bin maps to a number from 0 to `Cap`. In `Ship`, subtract one, always.

### 05-05-ex2 hint 3

`TypeOK` says `qty` is in the set of functions from `Bins` to `0..Cap`. `Ship` loses the `IF`. On the course's `MCStoreroom.cfg`, TLC then stops inside your `TypeOK` with "Evaluating invariant TypeOK failed.": asked whether the string "empty" is in `0..Cap`, it will not guess, so it reports an error rather than a violation. That error is the goal there.

### 05-mx hint 1

Read the course cfg's trace to the end. In its last state, which actions could still fire?

### 05-mx hint 2

The teammate's last cfg line turns off a check rather than fixing anything. A cabinet where every key is out and nobody can return one is stuck, and nothing about that is the design. Then read `Return`'s guard aloud.

### 05-mx hint 3

Delete the teammate's line from `KeyCabinet.cfg`. In `Return`, the guard should say the key is held by `p`, not that it is on its hook.

### 05-review hint 1

The teammate's cfg has one replica. With one replica, what are the majorities, and what does "some member of a majority has acknowledged" mean?

### 05-review hint 2

Run the reviewer's cfg and read the trace: how many replicas had acknowledged when the leader committed? Then read `Commit`'s guard quantifier by quantifier. The course's `MCQuorumCommit.cfg` also wants a commit before every replica has acknowledged, so waiting for everyone is not the fix.

### 05-review hint 3

The guard asks whether some majority has *some* member in `acked`. It should ask whether some majority has *every* member in `acked`. The inner quantifier changes; the outer one stays. Swapping the outer one instead passes with three replicas and fails `MCQuorumCommit.four.cfg`.

### 05-ai1 hint 1

Predict the count before you run anything. Three flags have how many combinations, and how many of them contain both conflicting flags? Compare with TLC's distinct count.

### 05-ai1 hint 2

`Conflicting` is a set of two flags. `Conflicting \in enabled` asks whether that set is one of the flags in `enabled`. Is it ever?

### 05-ai1 hint 3

Change only `NoConflict`, so that it asks whether the conflicting pair is a subset of `enabled`, and run the check. `TurnOn` has the same slip; leave it for now, because the counterexample is the goal. If `MCFeatureFlags.pair.cfg` or `MCFeatureFlags.third.cfg` still says the flaw is there, your `NoConflict` is about something other than the pair being on.

### 05-gate hint 1

Start with `TypeOK` and `Init`: `cal` is a function from pairs of room and slot, and `held` a function from people to sets of pairs. Then write `Book` with every rule in the README as its own guard, one conjunct each.

### 05-gate hint 2

Every action changes both calendars, or neither. Write each new value from unprimed values, with `EXCEPT` and `@`. A person's slot is busy if some pair in their `held` has that slot as its second part.

### 05-gate hint 3

`Safety` is a conjunction of three state predicates over `cal` and `held`: one ties the room calendars to the personal calendars, one is about a person and a slot, and one is about a person's number of bookings.

### 05-gate-twin hint 1

Start with `TypeOK` and `Init`: `shelf` is a function from pairs of copy and title, and `loans` a function from members to sets of pairs. Then write `Borrow` with every rule in the README as its own guard, one conjunct each.

### 05-gate-twin hint 2

Every action changes both records, or neither. Write each new value from unprimed values, with `EXCEPT` and `@`. A member already has a title if some pair on their card has that title as its second part.

### 05-gate-twin hint 3

`Safety` is a conjunction of three state predicates over `shelf` and `loans`: one ties the shelf to the cards, one is about a member and a title, and one is about a member's number of loans.

### 05-01 check your explanation

**A good answer:** "The guard `~\E t \in Seats : <<t, g>> \in bookings` refuses a guest who already holds a seat, and `OneSeatPerGuest` checks that no guest holds two different seats. The course's check showed my invariant fails on a box office where a guest may hold two of three seats, so in that model it is not weaker than the rule. It relies on the guard being the only way into `bookings`; a second action that adds pairs would need the same guard. TLC checked two seats and two guests, with `HouseFull` reached; nothing about larger theatres or concurrent sales."

**A weak answer:** "I added the rule and TLC passed." It does not say what the invariant claims, why a pass on the guarded spec is not enough, or what the model leaves out.

### 05-02 check your explanation

**A good answer:** "The chart is now one function over pairs, `seat \in [Shows \X Seats -> Guests \cup {Free}]`, so `seat[sh, s]` is one value and a seat at one show cannot hold two guests. `Book(sh, s, g)` checks the seat is free and `g` holds no seat at that show, so the rule is per show, and `GuestAtBoth` confirms a guest can sit at both shows. It assumes a seat at one show is independent of the same seat at the other; a rule such as "a guest keeps the same seat for both shows" would need a new guard and a new invariant. TLC checked two shows, two seats and two guests, from the empty house."

**A weak answer:** "I changed every `seat[s]` to `seat[sh, s]`." It describes the edit, not why the new shape is right, and names no assumption or bound.

### 05-03 check your explanation

**A good answer:** "My guard refuses a share when write is in `R` and read is in neither `R` nor what `v` already holds, so `v` never ends up with write alone. All four witnesses are reached, so the fix still allows sharing write, sharing read on its own, topping up a reader with write alone, and giving both rights at once to a guest who has none. It assumes rights only arrive through `Share`; an admin action that grants write directly would need the same check. TLC checked one owner, two guests, two rights and a log of the newest two shares."

**A weak answer:** "I stopped people sharing write." That fix would fail the `GuestWrites` witness, and the answer says nothing about what the model covers.

### 05-04 check your explanation

**A good answer:** "`Deliver` now uses `\E n \in 1..MaxDelivery`, so TLC tries every offer size, and the bin takes `fits`, all `n` or the room left, with the rest recorded in `back`. With `CHOOSE`, every offer had the same size and the overflow was never tried, though coverage was green. It assumes the driver always takes back what does not fit; a storeroom that could put overflow in another bin would need a different action. TLC checked two bins with `Cap = 3` and `MaxDelivery = 2`."

**A weak answer:** "`CHOOSE` was wrong, so I used `\E`." It does not say what `CHOOSE` hid, why the passing checks missed it, or what the fix assumes.

### 05-05 check your explanation

**A good answer:** "`TypeOK` says every bin holds a number from 0 to `Cap`; the teammate's version only said every bin had an entry, which a string satisfies. Now TLC stops inside `TypeOK`, at the step that wrote "empty", rather than later in `Receive`. `Ship` now always subtracts one, and the report derives empty bins from the numbers, so no value of another kind enters `qty`. It assumes nothing else writes to `qty`. TLC checked two bins with `Cap = 2`; it says nothing about larger stores."

**A weak answer:** "TLA+ had a type error, and I fixed the type." TLA+ has no types; the answer misses that `TypeOK` is an invariant someone has to write, and that a weak one passes silently.
