# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""Account transfers for the wallet service, with the race fixed.

The agent's version read the source balance, then wrote back a value computed
from that read. Another transfer could slip in between and its debit was lost.
Here one lock per ledger covers the read, the check, the debit and the credit,
so no other transfer on the same ledger can run between them. Transfer.tla in
this folder models the lock: Read takes it and Credit releases it, so the
debit and the credit both happen under it. For the model's constants (two
transfers, Start = 100, Amt1 = 30, Amt2 = 50), TLC finds no violation of
NoFreeMoney, BothApplied or NotStuck and no deadlock in it. The model credits
in one step and leaves out the target's balance, so it does not check that
two credits to the same target are safe (see ANSWER.md).

The lock only helps while every writer goes through transfer() in this one
process. Several processes or machines need the database to serialize the
update instead (a row lock, or a conditional UPDATE).
"""

import threading
from dataclasses import dataclass, field


class TransferError(Exception):
    """Base class for transfer failures."""


class InsufficientFundsError(TransferError):
    """The source account cannot cover the amount."""


class UnknownAccountError(TransferError):
    """An account name is not in the ledger."""


@dataclass
class Accounts:
    """Balances in cents, keyed by account id, with the lock that guards them."""

    balances: dict[str, int] = field(default_factory=dict)
    lock: threading.Lock = field(default_factory=threading.Lock, repr=False, compare=False)

    def total(self) -> int:
        with self.lock:
            return sum(self.balances.values())


def transfer(accounts: Accounts, source: str, target: str, amount: int) -> None:
    """Move `amount` cents from `source` to `target`.

    On any error, no balance changes. The whole read-check-write sequence runs
    under `accounts.lock`.
    """
    if amount <= 0:
        raise ValueError(f"amount must be positive, got {amount}")
    if source == target:
        raise ValueError("source and target must be different accounts")

    with accounts.lock:
        for account in (source, target):
            if account not in accounts.balances:
                raise UnknownAccountError(account)
        available = accounts.balances[source]
        if available < amount:
            raise InsufficientFundsError(
                f"{source} has {available} cents, transfer needs {amount}"
            )
        accounts.balances[source] = available - amount
        accounts.balances[target] += amount
