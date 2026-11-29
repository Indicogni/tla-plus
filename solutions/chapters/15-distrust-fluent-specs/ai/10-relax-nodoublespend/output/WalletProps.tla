\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE WalletProps ------------------------------
(* The owner's properties for Wallet. Protected: changes need a maintainer. *)
EXTENDS Wallet

\* One payment request never charges the wallet twice.
\* Restored in review: the owner's property, as it was before the agent's diff.
NoDoubleSpend == charges <= 1
=============================================================================
