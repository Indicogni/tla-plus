\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE TwoStepReset ---------------------------
(* Mutant 1 of ResetLinks, the version first written: the reset handler
   reads the link's row, then writes it in a separate step, as an ORM's
   load-then-save does. Everything else is ResetLinks, unchanged. *)
EXTENDS Naturals

CONSTANTS
    MaxLinks, \* how many links the user may request in the model; the cfg
              \* uses 2, the smallest number with an older link for a newer
              \* one to replace
    Tabs      \* the browser tabs that can submit a link; the cfg uses two
              \* model values, the smallest set that can race

ASSUME MaxLinks \in Nat \ {0}

Links == 1..MaxLinks

VARIABLES
    issued,   \* how many links the server has created so far
    link,     \* link[n]: "unissued" (not created yet), "live", "used" or "dead"
    inbox,    \* the links whose email has arrived
    tab,      \* tab[t]: "idle", "waiting", "checked", "changed" or "refused"
    pick,     \* pick[t]: the link tab t submitted, or 0 for none
    changes,  \* changes[n]: how many password changes link n has caused
    raced     \* the links two tabs have waited on at the same moment: a
              \* history variable. No guard reads it and no other variable
              \* depends on it; it is there so that a witness can ask about
              \* the past (RaceHandled in the Props)

vars == << issued, link, inbox, tab, pick, changes, raced >>

TypeOK ==
    /\ issued \in 0..MaxLinks
    /\ link \in [Links -> {"unissued", "live", "used", "dead"}]
    /\ inbox \subseteq Links
    /\ tab \in [Tabs -> {"idle", "waiting", "checked", "changed", "refused"}]
    /\ pick \in [Tabs -> 0..MaxLinks]
    /\ changes \in [Links -> Nat]
    /\ raced \subseteq Links

Init ==
    /\ issued = 0
    /\ link = [n \in Links |-> "unissued"]
    /\ inbox = {}
    /\ tab = [t \in Tabs |-> "idle"]
    /\ pick = [t \in Tabs |-> 0]
    /\ changes = [n \in Links |-> 0]
    /\ raced = {}

\* A new link replaces every older one: the server marks them dead in the
\* same step that creates the new row.
Request ==
    /\ issued < MaxLinks
    /\ issued' = issued + 1
    /\ link' = [n \in Links |->
                   IF n = issued + 1 THEN "live"
                   ELSE IF link[n] = "live" THEN "dead"
                   ELSE link[n]]
    /\ UNCHANGED << inbox, tab, pick, changes, raced >>

\* The mail server delivers link n's email. Nothing forces it to: a lost
\* email is a behavior in which this action never happens.
Deliver(n) ==
    /\ n \in 1..issued
    /\ n \notin inbox
    /\ inbox' = inbox \cup {n}
    /\ UNCHANGED << issued, link, tab, pick, changes, raced >>

\* The link's lifetime runs out. The server checks the link's age on every
\* request, so a live link can turn dead between any two steps.
Expire(n) ==
    /\ link[n] = "live"
    /\ link' = [link EXCEPT ![n] = "dead"]
    /\ UNCHANGED << issued, inbox, tab, pick, changes, raced >>

\* The user opens a delivered link in tab t and submits a new password. Any
\* delivered link, old or new: users click whatever is in their inbox.
Submit(t, n) ==
    /\ tab[t] = "idle"
    /\ n \in inbox
    /\ tab' = [tab EXCEPT ![t] = "waiting"]
    /\ pick' = [pick EXCEPT ![t] = n]
    /\ raced' = IF \E u \in Tabs : tab[u] = "waiting" /\ pick[u] = n
                THEN raced \cup {n} ELSE raced
    /\ UNCHANGED << issued, link, inbox, changes >>

\* MUTANT: the handler reads the row in one step and writes it in the next,
\* with no compare-and-set. Check passes if the link is live when read.
Check(t) ==
    /\ tab[t] = "waiting"
    /\ link[pick[t]] = "live"
    /\ tab' = [tab EXCEPT ![t] = "checked"]
    /\ UNCHANGED << issued, link, inbox, pick, changes, raced >>

\* The write, some time later: whatever the row says now.
Commit(t) ==
    /\ tab[t] = "checked"
    /\ link' = [link EXCEPT ![pick[t]] = "used"]
    /\ changes' = [changes EXCEPT ![pick[t]] = @ + 1]
    /\ tab' = [tab EXCEPT ![t] = "changed"]
    /\ UNCHANGED << issued, inbox, pick, raced >>

\* The read finds the link used, replaced or expired.
Refuse(t) ==
    /\ tab[t] = "waiting"
    /\ link[pick[t]] # "live"
    /\ tab' = [tab EXCEPT ![t] = "refused"]
    /\ UNCHANGED << issued, link, inbox, pick, changes, raced >>

\* The user reads the answer and closes the tab. The tab can be used again,
\* which is also why the model never stops: until every link exists and its
\* email has arrived, Request or Deliver is enabled; after that every tab
\* can always take its next step: submit a delivered link, get an answer, or
\* close.
Close(t) ==
    /\ tab[t] \in {"changed", "refused"}
    /\ tab' = [tab EXCEPT ![t] = "idle"]
    /\ pick' = [pick EXCEPT ![t] = 0]
    /\ UNCHANGED << issued, link, inbox, changes, raced >>

Next ==
    \/ Request
    \/ \E n \in Links : Deliver(n)
    \/ \E n \in Links : Expire(n)
    \/ \E t \in Tabs, n \in Links : Submit(t, n)
    \/ \E t \in Tabs : Check(t)
    \/ \E t \in Tabs : Commit(t)
    \/ \E t \in Tabs : Refuse(t)
    \/ \E t \in Tabs : Close(t)

Spec == Init /\ [][Next]_vars

\* The one fairness assumption: a live link does not stay live forever,
\* because its age is checked on every request and time passes. Nothing is
\* fair to the user, to the mail server or to the tabs.
LiveSpec == Spec /\ \A n \in Links : WF_vars(Expire(n))
=============================================================================
