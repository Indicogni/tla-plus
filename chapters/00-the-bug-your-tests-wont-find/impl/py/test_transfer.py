# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""Tests for transfer.py. Run from this folder: python3 -m unittest

Ten opening balances times five amounts, checked four ways each: 200 tests.
They are sequential and deterministic, and they all pass. Notice what they
have in common: every test calls transfer() and waits for it to return
before it calls transfer() again.
"""

import unittest

from transfer import InsufficientFunds, Ledger, transfer

OPENING_BALANCES = [0, 1, 29, 30, 31, 50, 79, 80, 100, 1000]
AMOUNTS = [-1, 0, 30, 50, 80]


def expected_error(balance, amount):
    """What transfer() should raise for this balance and amount, or None."""
    if amount <= 0:
        return ValueError
    if balance < amount:
        return InsufficientFunds
    return None


def run(ledger, src, dst, amount):
    """Call transfer() and report whether it went through."""
    try:
        transfer(ledger, src, dst, amount)
        return True
    except (ValueError, InsufficientFunds):
        return False


class TransferTests(unittest.TestCase):
    """Filled in below: one method per balance, amount and check."""

    def check_source(self, balance, amount):
        ledger = Ledger({"a": balance, "b": 0})
        error = expected_error(balance, amount)
        if error:
            with self.assertRaises(error):
                transfer(ledger, "a", "b", amount)
            self.assertEqual(ledger.balance("a"), balance)
        else:
            transfer(ledger, "a", "b", amount)
            self.assertEqual(ledger.balance("a"), balance - amount)

    def check_destination(self, balance, amount):
        ledger = Ledger({"a": balance, "b": 7})
        went_through = run(ledger, "a", "b", amount)
        self.assertEqual(went_through, expected_error(balance, amount) is None)
        self.assertEqual(ledger.balance("b"), 7 + amount if went_through else 7)

    def check_total(self, balance, amount):
        ledger = Ledger({"a": balance, "b": 7, "c": 11})
        before = ledger.total()
        run(ledger, "a", "b", amount)
        self.assertEqual(ledger.total(), before)

    def check_twice(self, balance, amount):
        ledger = Ledger({"a": balance, "b": 0, "c": 0})
        first = run(ledger, "a", "b", amount)
        second = run(ledger, "a", "c", amount)
        sent = amount * (int(first) + int(second))
        self.assertEqual(ledger.balance("a"), balance - sent)
        self.assertEqual(ledger.balance("b") + ledger.balance("c"), sent)
        self.assertGreaterEqual(ledger.balance("a"), 0)


def _add_test(check, balance, amount):
    def test(self):
        getattr(self, "check_" + check)(balance, amount)
    sign = "minus" if amount < 0 else ""
    name = f"test_{check}_balance_{balance}_amount_{sign}{abs(amount)}"
    setattr(TransferTests, name, test)


for _check in ["source", "destination", "total", "twice"]:
    for _balance in OPENING_BALANCES:
        for _amount in AMOUNTS:
            _add_test(_check, _balance, _amount)


if __name__ == "__main__":
    unittest.main()
