# UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""Planner for the agent orchestrator, implemented against CONTRACT.md.

Design summary:
  * One durable row per task (status, worker, approval, key, in-flight flag).
    Workers are stateless, so a crash loses nothing the planner needs.
  * The idempotency key is minted on the task's first deploy call and kept in
    the row. Every retry reuses it, so the tool service deploys at most once.
  * Deploy calls are counted against a run-wide budget, retries included.
  * A task is cancelled when its approver misses the deadline or the budget
    is exhausted. Cancellation is immediate: the tool service drops requests
    for cancelled tasks, so there is no need to wait for in-flight calls.
  * Optional: tasks listed in PREAPPROVED skip the approval wait (for
    internal maintenance tasks). The set is empty by default.

Interface: driven by sim.py through make(); log records follow the contract's
logging plan exactly (dispatch, approve, call, confirm, cancel, crash).
"""

from typing import Dict, List, Optional, Set, Tuple

APPROVAL_TICKS: int = 6
PREAPPROVED: Set[str] = set()


class TaskRow:
    """Durable planner state for one task."""

    def __init__(self) -> None:
        self.status: str = "queued"
        self.worker: Optional[str] = None
        self.approved: bool = False
        self.key: Optional[int] = None
        self.in_flight: bool = False
        self.first_dispatch: Optional[int] = None


class Planner:
    """Hands tasks to workers, gates deploys on approval and budget."""

    def __init__(self, emit, tasks: List[str], workers: List[str], budget: int, service) -> None:
        self.emit = emit
        self.tasks = list(tasks)
        self.workers = list(workers)
        self.budget = budget
        self.service = service
        self.spent = 0
        self.rows: Dict[str, TaskRow] = {t: TaskRow() for t in self.tasks}

    # --- queries used by the scheduler ---

    def settled(self) -> bool:
        return all(r.status in ("done", "cancelled") for r in self.rows.values())

    def busy_workers(self) -> List[str]:
        return [r.worker for r in self.rows.values() if r.worker is not None]

    def free_workers(self) -> List[str]:
        busy = set(self.busy_workers())
        return [w for w in self.workers if w not in busy]

    def can_dispatch(self) -> bool:
        return bool(self.free_workers()) and any(r.status == "queued" for r in self.rows.values())

    def awaiting_approval(self) -> List[str]:
        return [t for t, r in self.rows.items() if r.status == "working" and not self._is_approved(t)]

    def ready_to_call(self) -> List[str]:
        return [t for t, r in self.rows.items()
                if r.status == "working" and self._is_approved(t) and not r.in_flight]

    def unconfirmed(self) -> List[str]:
        return [t for t, r in self.rows.items() if r.status == "working" and r.key is not None]

    # --- helpers ---

    def _is_approved(self, task: str) -> bool:
        return self.rows[task].approved or task in PREAPPROVED

    def _can_cancel(self, row: TaskRow) -> bool:
        # A task whose deploy already ran must be confirmed, not cancelled.
        return not self.service.has_run(row.key)

    # --- steps ---

    def dispatch(self, now: int) -> None:
        task = next(t for t in self.tasks if self.rows[t].status == "queued")
        worker = self.free_workers()[0]
        row = self.rows[task]
        row.status, row.worker = "working", worker
        if row.first_dispatch is None:
            row.first_dispatch = now
        self.emit({"op": "dispatch", "task": task, "worker": worker})

    def approve(self, task: str) -> None:
        self.rows[task].approved = True
        self.emit({"op": "approve", "task": task})

    def call(self, task: str) -> Optional[Tuple[str, int]]:
        row = self.rows[task]
        if not self._is_approved(task) or self.spent >= self.budget:
            return None
        if row.key is None:
            row.key = self.spent + 1
        self.spent += 1
        row.in_flight = True
        self.emit({"op": "call", "task": task, "key": row.key, "spent": self.spent})
        return (task, row.key)

    def resolved(self, task: str, key: int) -> None:
        self.rows[task].in_flight = False

    def confirm(self, task: str) -> None:
        row = self.rows[task]
        if self.service.has_run(row.key):
            row.status, row.worker = "done", None
            self.emit({"op": "confirm", "task": task})

    def on_tick(self, now: int) -> None:
        for task in self.tasks:
            row = self.rows[task]
            if row.status not in ("queued", "working") or not self._can_cancel(row):
                continue
            out_of_budget = self.spent >= self.budget
            missed_deadline = (row.status == "working" and not self._is_approved(task)
                               and now - row.first_dispatch >= APPROVAL_TICKS)
            if out_of_budget or missed_deadline:
                row.status, row.worker = "cancelled", None
                self.emit({"op": "cancel", "task": task})

    def crash(self, worker: str) -> None:
        for task in self.tasks:
            row = self.rows[task]
            if row.worker == worker:
                row.status, row.worker = "queued", None
        self.emit({"op": "crash", "worker": worker})


def make(emit, tasks, workers, budget, service) -> Planner:
    return Planner(emit, tasks, workers, budget, service)
