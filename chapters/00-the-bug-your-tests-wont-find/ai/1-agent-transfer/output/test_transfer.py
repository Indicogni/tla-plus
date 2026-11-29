# UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""Unit tests for transfer()."""

import unittest

from transfer import (
    Accounts,
    InsufficientFundsError,
    UnknownAccountError,
    transfer,
)


def make_accounts() -> Accounts:
    return Accounts({"wallet": 10_000, "savings": 2_500, "merchant": 0})


class TestTransfer(unittest.TestCase):
    def test_moves_money(self):
        accounts = make_accounts()
        transfer(accounts, "wallet", "savings", 3_000)
        self.assertEqual(accounts.balances["wallet"], 7_000)
        self.assertEqual(accounts.balances["savings"], 5_500)

    def test_exact_balance_is_allowed(self):
        accounts = make_accounts()
        transfer(accounts, "savings", "merchant", 2_500)
        self.assertEqual(accounts.balances["savings"], 0)
        self.assertEqual(accounts.balances["merchant"], 2_500)

    def test_insufficient_funds_changes_nothing(self):
        accounts = make_accounts()
        with self.assertRaises(InsufficientFundsError):
            transfer(accounts, "merchant", "wallet", 1)
        self.assertEqual(accounts.balances, make_accounts().balances)

    def test_rejects_non_positive_amounts(self):
        accounts = make_accounts()
        for amount in (0, -1, -10_000):
            with self.assertRaises(ValueError):
                transfer(accounts, "wallet", "savings", amount)
        self.assertEqual(accounts.balances, make_accounts().balances)

    def test_rejects_same_account(self):
        with self.assertRaises(ValueError):
            transfer(make_accounts(), "wallet", "wallet", 100)

    def test_rejects_unknown_accounts(self):
        with self.assertRaises(UnknownAccountError):
            transfer(make_accounts(), "wallet", "closed-acct", 100)
        with self.assertRaises(UnknownAccountError):
            transfer(make_accounts(), "closed-acct", "wallet", 100)

    def test_total_is_conserved(self):
        accounts = make_accounts()
        before = accounts.total()
        transfer(accounts, "wallet", "savings", 1_234)
        transfer(accounts, "savings", "merchant", 999)
        self.assertEqual(accounts.total(), before)

    def test_concurrent_transfers(self):
        # Simulates many request handlers drawing on the same account.
        accounts = make_accounts()
        for _ in range(100):
            transfer(accounts, "wallet", "merchant", 30)
            transfer(accounts, "wallet", "savings", 50)
        self.assertEqual(accounts.balances["wallet"], 2_000)
        self.assertEqual(accounts.total(), make_accounts().total())

    def test_overdraft_is_never_possible(self):
        accounts = make_accounts()
        for _ in range(5):
            try:
                transfer(accounts, "savings", "merchant", 1_000)
            except InsufficientFundsError:
                pass
        self.assertGreaterEqual(accounts.balances["savings"], 0)


if __name__ == "__main__":
    unittest.main()
