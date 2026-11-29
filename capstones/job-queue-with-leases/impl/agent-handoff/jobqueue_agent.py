# UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""Leased job queue, built from CONTRACT.md (provenance: curated, see provenance.json).

Implements the queue interface from the contract: receive, ack, nack and the
visibility timer, with dead-lettering after MAX_RECEIVES deliveries. Every
decision is logged in the contract's record format.

Notes:
- State lives in one dict per job, so a snapshot is a plain copy.
- Settling (ack or nack) is keyed by job id. The receipt number is logged
  for traceability; the job id already identifies the work, and keying on
  the id keeps settlement idempotent for clients that retry.
- The visibility timer and the dead-letter rule match the contract.
"""

MAX_RECEIVES = 3
VISIBILITY = 2

QUEUED, LEASED, DONE, DEAD = "queued", "leased", "done", "dead"


class LeasedQueue:
    def __init__(self, log, job_ids):
        self.log = log
        self.clock = 0
        self.table = {j: {"state": QUEUED, "receives": 0, "expires_at": 0} for j in job_ids}
        self.order = list(job_ids)

    # -- helpers ---------------------------------------------------------

    def _settleable(self, rec):
        """A job can be settled while it is out on a lease."""
        return rec["state"] == LEASED

    def _after_failure(self, rec):
        return DEAD if rec["receives"] >= MAX_RECEIVES else QUEUED

    # -- visibility timer ------------------------------------------------

    def tick(self):
        self.clock += 1
        for j in self.order:
            rec = self.table[j]
            if rec["state"] == LEASED and self.clock >= rec["expires_at"]:
                rec["state"] = self._after_failure(rec)
                self.log({"op": "expire", "job": j, "to": rec["state"]})

    # -- consumer API ----------------------------------------------------

    def receive(self, worker):
        for j in self.order:
            rec = self.table[j]
            if rec["state"] == QUEUED:
                rec["state"] = LEASED
                rec["receives"] += 1
                rec["expires_at"] = self.clock + VISIBILITY
                self.log({"op": "receive", "w": worker, "job": j, "n": rec["receives"]})
                return j, rec["receives"]
        return None

    def ack(self, worker, job_id, receipt):
        rec = self.table[job_id]
        ok = self._settleable(rec)
        if ok:
            rec["state"] = DONE
        self.log({"op": "ack", "w": worker, "job": job_id, "n": receipt, "ok": ok})
        return ok

    def nack(self, worker, job_id, receipt):
        rec = self.table[job_id]
        ok = self._settleable(rec)
        entry = {"op": "nack", "w": worker, "job": job_id, "n": receipt, "ok": ok}
        if ok:
            rec["state"] = self._after_failure(rec)
            entry["to"] = rec["state"]
        self.log(entry)
        return ok

    def settled(self):
        return all(rec["state"] in (DONE, DEAD) for rec in self.table.values())


def make(log, jobs):
    return LeasedQueue(log, jobs)
