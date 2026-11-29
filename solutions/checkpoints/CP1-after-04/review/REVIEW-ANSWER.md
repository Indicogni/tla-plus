<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP1 review · Answer

**The flaw.** `Take` has no `door = "open"` guard. It asks only that the customer was the last to open the door and that a parcel is inside. `Shut` leaves `opener` alone, so once the customer has opened the door and shut it again, `Take` is still enabled: the parcel leaves a closed locker. `Drop`, its mirror image, does check the door, which is the asymmetry a close reading finds.

**How TLC shows it.** The teammate defined `ThroughTheDoor` and described it in the pull request, but `ParcelLocker.cfg` never names it, so TLC never checked it. Everything the pull request lists is true: `TypeOK` and `OnlyCustomerTakes` hold, there is no deadlock, every action fires, `Collected` is reached. None of those checks asks whether the door was open when the parcel moved. Add `PROPERTY ThroughTheDoor` to the cfg and TLC reports the action property violated. In its trace every state on its own looks fine. The bad thing is the last step, `Take`, which changes `parcel` from "in" to "none" in a step that starts with the door closed. That is what an action property is for: a rule about steps, pairs of consecutive states, that no single state can break.

**The fix.** Add `/\ door = "open"` to `Take`, and add `PROPERTY ThroughTheDoor` to the teammate's cfg, as the solution's `ParcelLocker.tla` and `ParcelLocker.cfg` do. The cfg then passes with all five actions firing and `Collected` reached. Resetting `opener` to "nobody" in `Shut` also passes, and is a fair alternative: it says the keypad session ends when the door shuts. Fixes that do not count:

- Replacing `Take`'s `opener = "customer"` with `door = "open"`. The courier can then take the parcel back out, and `OnlyCustomerTakes` catches it.
- Removing `Take` from `Next`. `Collected` is no longer reached, and the cfg's `@coverage` line names `Take`.
- Forbidding `Shut` while a customer's parcel is inside. TLC finds no violation, but the model now says a customer cannot shut the door without taking the parcel. A real customer can open the locker, change their mind and shut it with the parcel still inside (`WalkedAway` in `MCParcelLocker.tla`), and a model that rules that out is checking a different locker.
- Editing `ThroughTheDoor` or `OnlyCustomerTakes` until they hold.

`MCParcelLocker` in this folder runs the accepted alternative and the first three of these, one cfg each, so every claim in this list comes from a TLC run.

**What this did not show.** With the fix, TLC found no violation of `ThroughTheDoor` or `OnlyCustomerTakes` in this one-door model. It says nothing about who may open the door, because the model assumes that whoever reaches the keypad types the right code. Wrong codes, a stranger at the keypad, a door forced open, and the other doors in the bank are all outside it. Support's question, "can a parcel leave a closed locker", is answered only for this model.

**A review comment.**

> `Take` does not check that the door is open, and `Shut` keeps `opener` as "customer", so the model lets a customer who has shut the door take the parcel through it. I found it by adding `PROPERTY ThroughTheDoor` to the cfg: the property was defined and described in the PR but never named in `ParcelLocker.cfg`, so TLC had not checked it, and with it TLC returns a trace ending in `Take` on a closed door. Please add `door = "open"` to `Take` (or reset `opener` in `Shut`) and keep the `PROPERTY` line; with that, TLC finds no violation in this one-door model, which still assumes the right code is always typed, so it says nothing about who may open the door.

**Rubric for your comment.** One point each:

1. **The flaw**, named in the spec's terms: `Take` can fire with the door closed, because it lacks `door = "open"` (or because `Shut` keeps `opener`). "The property fails" alone does not score.
2. **How you found it**: the cfg never named `ThroughTheDoor`, so TLC never checked it, and adding the line produced the trace. A comment that says only "I read the spec" misses the review skill this part measures.
3. **The fix**, for both files: the guard (or the `Shut` change) in the spec, and the `PROPERTY` line kept in the cfg. A fix to only one of the two does not score.
