\* UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ReleasePointer ----------------------------
(* A release pipeline publishes version v2 of an installer to an object
   store. The store holds the installers, and a small key, latest, names the
   one clients should download. A client reads latest, then downloads the
   installer it names. Each label is one call to the store. *)
EXTENDS Naturals

(* --algorithm ReleasePointer
variables
    stored = {"v1"},   \* the installers in the store
    latest = "v1",     \* the key clients read to find the current installer
    got = "none";      \* what the client's download returned

process publisher = "publisher"
begin
  Point:   latest := "v2";
  Upload:  stored := stored \cup {"v2"};
end process;

process client = "client"
variables want = "none";
begin
  Resolve: want := latest;
  Fetch:   got := IF want \in stored THEN want ELSE "missing";
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, stored, latest, got, want

vars == << pc, stored, latest, got, want >>

ProcSet == {"publisher"} \cup {"client"}

Init == (* Global variables *)
        /\ stored = {"v1"}
        /\ latest = "v1"
        /\ got = "none"
        (* Process client *)
        /\ want = "none"
        /\ pc = [self \in ProcSet |-> CASE self = "publisher" -> "Point"
                                        [] self = "client" -> "Resolve"]

Point == /\ pc["publisher"] = "Point"
         /\ latest' = "v2"
         /\ pc' = [pc EXCEPT !["publisher"] = "Upload"]
         /\ UNCHANGED << stored, got, want >>

Upload == /\ pc["publisher"] = "Upload"
          /\ stored' = (stored \cup {"v2"})
          /\ pc' = [pc EXCEPT !["publisher"] = "Done"]
          /\ UNCHANGED << latest, got, want >>

publisher == Point \/ Upload

Resolve == /\ pc["client"] = "Resolve"
           /\ want' = latest
           /\ pc' = [pc EXCEPT !["client"] = "Fetch"]
           /\ UNCHANGED << stored, latest, got >>

Fetch == /\ pc["client"] = "Fetch"
         /\ got' = (IF want \in stored THEN want ELSE "missing")
         /\ pc' = [pc EXCEPT !["client"] = "Done"]
         /\ UNCHANGED << stored, latest, want >>

client == Resolve \/ Fetch

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == publisher \/ client
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ stored \subseteq {"v1", "v2"}
    /\ latest \in {"v1", "v2"}
    /\ want \in {"none", "v1", "v2"}
    /\ got \in {"none", "v1", "v2", "missing"}

\* No client ever follows latest to an installer that is not there.
NoBrokenDownload == got # "missing"

\* Witnesses: a client downloads the old installer, and one downloads the new.
GotOld == got = "v1"
GotNew == got = "v2"
=============================================================================
