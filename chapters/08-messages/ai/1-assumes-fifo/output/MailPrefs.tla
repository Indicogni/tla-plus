\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE MailPrefs -------------------------------
(* Newsletter preferences. The user toggles "send me the newsletter" on the
   settings page; each toggle sends a request to the preferences service over
   a link, and the service records the latest request it handled.

   Model notes:
   - The link is a queue: requests wait in it until the service handles them,
     which covers network delay and a slow service.
   - Toggles are bounded by MaxClicks to keep the state space finite. *)
EXTENDS Naturals, Sequences

CONSTANT MaxClicks  \* toggles per behavior; 3 covers subscribe, unsubscribe,
                    \* subscribe again

VARIABLES
    clicks,     \* toggles so far
    wanted,     \* what the user last chose: TRUE means subscribed
    link,       \* requests in flight, "sub" or "unsub"
    subscribed  \* what the service has recorded

vars == << clicks, wanted, link, subscribed >>

TypeOK ==
    /\ clicks \in 0..MaxClicks
    /\ wanted \in BOOLEAN
    /\ link \in Seq({"sub", "unsub"})
    /\ subscribed \in BOOLEAN

Init ==
    /\ clicks = 0
    /\ wanted = FALSE
    /\ link = << >>
    /\ subscribed = FALSE

\* The user flips the toggle; the page sends the matching request.
Toggle ==
    /\ clicks < MaxClicks
    /\ clicks' = clicks + 1
    /\ wanted' = ~wanted
    /\ link' = Append(link, IF wanted THEN "unsub" ELSE "sub")
    /\ UNCHANGED subscribed

\* The service handles the next request on the link.
Handle ==
    /\ link # << >>
    /\ subscribed' = (Head(link) = "sub")
    /\ link' = Tail(link)
    /\ UNCHANGED << clicks, wanted >>

\* All toggles made and handled.
Finished ==
    /\ clicks = MaxClicks
    /\ link = << >>
    /\ UNCHANGED vars

Next ==
    \/ Toggle
    \/ Handle
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Once no request is in flight, the service agrees with the user.
ServiceAgrees == link = << >> => subscribed = wanted

\* Witnesses: the service records a subscription, and a user who changed
\* their mind ends up unsubscribed.
Subscribed == subscribed
ChangedMind == clicks = 2 /\ link = << >> /\ ~subscribed
=============================================================================
