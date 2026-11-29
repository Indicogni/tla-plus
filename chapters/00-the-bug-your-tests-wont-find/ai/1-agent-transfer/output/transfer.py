# UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""Account transfers for the wallet service.

transfer() is safe to call from concurrent request handlers. Each read and
each write of a dictionary entry is a single atomic operation in CPython, so
two requests cannot corrupt a balance and no lock is needed.
"""

from dataclasses import dataclass, field


class TransferError(Exception):
    """Base class for transfer failures."""


class InsufficientFundsError(TransferError):
    """The source account cannot cover the amount."""


class UnknownAccountError(TransferError):
    """An account name is not in the ledger."""


@dataclass
class Accounts:
    """Balances in cents, keyed by account id."""

    balances: dict[str, int] = field(default_factory=dict)

    def total(self) -> int:
        return sum(self.balances.values())


def transfer(accounts: Accounts, source: str, target: str, amount: int) -> None:
    """Move `amount` cents from `source` to `target`.

    Validates the request, checks funds, then debits and credits. On any
    error, no balance changes. Thread-safe: every operation on
    `accounts.balances` is atomic.
    """
    if amount <= 0:
        raise ValueError(f"amount must be positive, got {amount}")
    if source == target:
        raise ValueError("source and target must be different accounts")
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
