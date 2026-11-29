\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE WalletProps ------------------------------
(* The owner's properties for Wallet. Protected: changes need a maintainer. *)
EXTENDS Wallet

\* One payment request never charges the wallet twice.
NoDoubleSpend == charges <= 1
=============================================================================
