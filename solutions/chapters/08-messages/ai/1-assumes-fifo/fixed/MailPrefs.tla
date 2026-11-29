\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE MailPrefs -------------------------------
(* Newsletter preferences, repaired. Each toggle sends a request tagged with
   the click number. Requests go through a load balancer to any of several
   instances, so the link does not keep order: the service may handle any
   request in flight. The service records the highest click number it has
   applied and ignores a request with a lower one. Toggles are bounded by
   MaxClicks to keep the state space finite.

   Not modelled: Handle reads applied, compares and writes it in one atomic
   step, so a real service with several instances must do the same as one
   conditional update in the shared database, not as a read followed by a
   write. Click numbers come from one page's counter; with several tabs or
   devices, numbers must come from the server or the database. *)
EXTENDS Naturals, Sequences

CONSTANT MaxClicks  \* toggles per behavior; 3 covers subscribe, unsubscribe,
                    \* subscribe again, so two requests can overtake a third

VARIABLES
    clicks,     \* toggles so far
    wanted,     \* what the user last chose: TRUE means subscribed
    link,       \* requests in flight: [op |-> "sub" or "unsub", n |-> click]
    subscribed, \* what the service has recorded
    applied     \* the highest click number the service has applied

vars == << clicks, wanted, link, subscribed, applied >>

Requests == [op : {"sub", "unsub"}, n : 1..MaxClicks]

TypeOK ==
    /\ clicks \in 0..MaxClicks
    /\ wanted \in BOOLEAN
    /\ link \in Seq(Requests)
    /\ subscribed \in BOOLEAN
    /\ applied \in 0..MaxClicks

Init ==
    /\ clicks = 0
    /\ wanted = FALSE
    /\ link = << >>
    /\ subscribed = FALSE
    /\ applied = 0

Drop(q, i) == SubSeq(q, 1, i - 1) \o SubSeq(q, i + 1, Len(q))

\* The user flips the toggle; the page sends the matching request, numbered.
Toggle ==
    /\ clicks < MaxClicks
    /\ clicks' = clicks + 1
    /\ wanted' = ~wanted
    /\ link' = Append(link, [op |-> IF wanted THEN "unsub" ELSE "sub", n |-> clicks + 1])
    /\ UNCHANGED << subscribed, applied >>

\* The service handles any request in flight. A newer click is applied; an
\* older one arrived late and is ignored.
Handle(i) ==
    /\ i \in 1..Len(link)
    /\ IF link[i].n > applied
          THEN /\ subscribed' = (link[i].op = "sub")
               /\ applied' = link[i].n
          ELSE UNCHANGED << subscribed, applied >>
    /\ link' = Drop(link, i)
    /\ UNCHANGED << clicks, wanted >>

\* All toggles made and handled.
Finished ==
    /\ clicks = MaxClicks
    /\ link = << >>
    /\ UNCHANGED vars

Next ==
    \/ Toggle
    \/ \E i \in 1..MaxClicks : Handle(i)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Once no request is in flight, the service agrees with the user.
ServiceAgrees == link = << >> => subscribed = wanted

\* Witnesses: the service records a subscription; a user who changed their
\* mind ends up unsubscribed; and a request is still in flight after a newer
\* one was applied.
Subscribed == subscribed
ChangedMind == clicks = 2 /\ link = << >> /\ ~subscribed
Overtaken == \E i \in 1..Len(link) : link[i].n < applied
=============================================================================
