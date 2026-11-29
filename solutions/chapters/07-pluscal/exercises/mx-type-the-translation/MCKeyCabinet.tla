\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCKeyCabinet -----------------------------
(* Your TypeOK for KeyCabinet's translation, and the course's three sloppy
   versions of the desk to test it on. *)
EXTENDS KeyCabinet

\* >>> GAP g1 (mixed): TypeOK for every variable of the translation, pc included. Read the VARIABLES lines of the translation first.
TypeOK ==
    /\ cabinet \subseteq Keys
    /\ key \in [Clerks -> Keys \cup {NoKey}]
    /\ pc \in [Clerks -> {"HandOut", "PutBack", "Done"}]
\* <<< GAP g1

\* The course's sloppy versions of PutBack. Leave everything below as it is.

\* A clerk puts the key back and writes the string "none" for an empty hand,
\* instead of the model value NoKey.
NoneString(self) ==
    /\ pc[self] = "PutBack"
    /\ cabinet' = cabinet \cup {key[self]}
    /\ key' = [key EXCEPT ![self] = "none"]
    /\ pc' = [pc EXCEPT ![self] = "Done"]

\* A clerk puts the key back and jumps to a label that does not exist.
LowercaseDone(self) ==
    /\ pc[self] = "PutBack"
    /\ cabinet' = cabinet \cup {key[self]}
    /\ key' = [key EXCEPT ![self] = NoKey]
    /\ pc' = [pc EXCEPT ![self] = "done"]

\* A clerk empties their hand before putting the key back, so the cabinet
\* receives NoKey instead of the key.
EmptyHand(self) ==
    /\ pc[self] = "PutBack"
    /\ cabinet' = cabinet \cup {NoKey}
    /\ key' = [key EXCEPT ![self] = NoKey]
    /\ pc' = [pc EXCEPT ![self] = "Done"]

NoneStringNext ==
    \/ \E self \in Clerks : HandOut(self) \/ NoneString(self)
    \/ Terminating

LowercaseDoneNext ==
    \/ \E self \in Clerks : HandOut(self) \/ LowercaseDone(self)
    \/ Terminating

EmptyHandNext ==
    \/ \E self \in Clerks : HandOut(self) \/ EmptyHand(self)
    \/ Terminating

NoneStringSpec == Init /\ [][NoneStringNext]_vars
LowercaseDoneSpec == Init /\ [][LowercaseDoneNext]_vars
EmptyHandSpec == Init /\ [][EmptyHandNext]_vars
=============================================================================
