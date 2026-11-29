\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCNameCart -----------------------------
(* A check on the answer to trace task 2, not a lesson model. The answer
   says three things beyond the one trace TLC printed: only an Expire of a
   paid name moves the shadow in a way the registrar forbids; limiting
   Expire to held names makes the checkout refine the registrar; and a
   mapping that sends the owner to Nobody in every state passes even on the
   broken checkout, so its pass is worth nothing. *)
EXTENDS NameCart

\* Every shadow step that is not a Register step is an Expire of a paid name.
OnlyExpireOfPaidBreaks ==
    [][(Shadow' # Shadow /\ ~Registry!Next) => (Expire /\ status = "paid")]_vars

\* The cleanup job as the registrar meant it: carts only.
CartExpire ==
    /\ status = "held"
    /\ status' = "free"
    /\ holder' = Nobody

FixedNext ==
    \/ \E c \in Customers : AddToCart(c)
    \/ Pay
    \/ CartExpire

FixedSpec == Init /\ [][FixedNext]_vars

\* The mapping a hurried reviewer might try: nobody ever owns the name.
Frozen == INSTANCE NameRegistry WITH owner <- Nobody
FrozenInit == Frozen!Init
FrozenStep == [][Frozen!Next]_Nobody

\* Witness: somebody owns the name, seen through the real mapping.
Owned == Shadow # Nobody
=============================================================================
