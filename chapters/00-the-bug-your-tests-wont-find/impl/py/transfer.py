# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""Move money between accounts held in memory.

This is the code from the chapter 00 hook. Every test in test_transfer.py
passes. Read transfer() and count its steps: specs/Transfer.tla models the
same three, Read, Debit and Credit.
"""


class InsufficientFunds(Exception):
    """The source account cannot cover the amount."""


class Ledger:
    """Balances by account name. A stand-in for a database table."""

    def __init__(self, balances):
        self._balances = dict(balances)

    def balance(self, account):
        return self._balances[account]

    def set_balance(self, account, amount):
        self._balances[account] = amount

    def total(self):
        return sum(self._balances.values())


def transfer(ledger, src, dst, amount):
    """Move `amount` from `src` to `dst`, or raise without changing anything."""
    if amount <= 0:
        raise ValueError("amount must be positive")
    if src == dst:
        raise ValueError("source and destination must differ")
    balance = ledger.balance(src)                           # Read
    if balance < amount:
        raise InsufficientFunds(f"{src} has {balance}, needs {amount}")
    ledger.set_balance(src, balance - amount)               # Debit
    ledger.set_balance(dst, ledger.balance(dst) + amount)   # Credit
