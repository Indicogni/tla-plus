# UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""Planner implementation B (provenance: curated, see provenance.json).

The planner keeps one durable row per task: its status, its worker, whether
a human approved it, and the last deploy request it sent. Workers hold
nothing a crash could lose. Each deploy request carries an idempotency key
from a run-wide counter, so no two requests can be confused at the tool
service, and the row remembers the request so a retry can be traced back to
it.

Driven by sim.py, which calls these methods and supplies the tool service.
Every log record is one step of the spec; see BRIEF.md, "The log".
"""

APPROVAL_TICKS = 6    # ticks a task may wait for its approver before it is cancelled


class DeployRequest:
    """One deploy call. The key comes from the planner's call counter."""

    def __init__(self, task, number):
        self.task = task
        self.key = number


class Row:
    def __init__(self):
        self.status = "queued"      # queued | working | done | cancelled
        self.worker = None
        self.approved = False
        self.request = None         # the last DeployRequest sent for this task
        self.in_flight = False      # a request for this task is on its way
        self.since = None           # tick of the first dispatch


class Planner:
    def __init__(self, emit, tasks, workers, budget, service):
        self.emit = emit
        self.tasks = list(tasks)
        self.workers = list(workers)
        self.budget = budget
        self.service = service
        self.spent = 0
        self.rows = {t: Row() for t in self.tasks}

    # ----- what the simulator may ask for -----

    def settled(self):
        return all(r.status in ("done", "cancelled") for r in self.rows.values())

    def busy_workers(self):
        return [r.worker for r in self.rows.values() if r.worker is not None]

    def free_workers(self):
        busy = set(self.busy_workers())
        return [w for w in self.workers if w not in busy]

    def can_dispatch(self):
        return bool(self.free_workers()) and any(r.status == "queued" for r in self.rows.values())

    def awaiting_approval(self):
        return [t for t, r in self.rows.items() if r.status == "working" and not r.approved]

    def ready_to_call(self):
        # A worker sends (again) only when nothing for its task is in flight.
        return [t for t, r in self.rows.items()
                if r.status == "working" and r.approved and not r.in_flight]

    def unconfirmed(self):
        return [t for t, r in self.rows.items() if r.status == "working" and r.request is not None]

    # ----- steps -----

    def dispatch(self, now):
        task = next(t for t in self.tasks if self.rows[t].status == "queued")
        worker = self.free_workers()[0]
        row = self.rows[task]
        row.status, row.worker = "working", worker
        if row.since is None:
            row.since = now
        self.emit({"op": "dispatch", "task": task, "worker": worker})

    def approve(self, task):
        self.rows[task].approved = True
        self.emit({"op": "approve", "task": task})

    def call(self, task):
        row = self.rows[task]
        if not row.approved or self.spent >= self.budget:
            return None
        request = DeployRequest(task, self.spent + 1)
        row.request = request
        self.spent += 1
        row.in_flight = True
        self.emit({"op": "call", "task": task, "key": request.key, "spent": self.spent})
        return (task, request.key)

    def resolved(self, task, key):
        # The request was handled or its deadline passed. The worker learns
        # that much, not whether the deploy ran: for that it asks (confirm).
        self.rows[task].in_flight = False

    def confirm(self, task):
        row = self.rows[task]
        if self.service.has_run(row.request.key):
            row.status, row.worker = "done", None
            self.emit({"op": "confirm", "task": task})

    def may_cancel(self, row):
        key = row.request.key if row.request is not None else None
        return not self.service.has_run(key) and not row.in_flight

    def on_tick(self, now):
        for task in self.tasks:
            row = self.rows[task]
            if row.status not in ("queued", "working") or not self.may_cancel(row):
                continue
            out_of_budget = self.spent >= self.budget
            no_answer = row.status == "working" and not row.approved and now - row.since >= APPROVAL_TICKS
            if out_of_budget or no_answer:
                row.status, row.worker = "cancelled", None
                self.emit({"op": "cancel", "task": task})

    def crash(self, worker):
        for task in self.tasks:
            row = self.rows[task]
            if row.worker == worker:
                row.status, row.worker = "queued", None
        self.emit({"op": "crash", "worker": worker})


def make(emit, tasks, workers, budget, service):
    return Planner(emit, tasks, workers, budget, service)
