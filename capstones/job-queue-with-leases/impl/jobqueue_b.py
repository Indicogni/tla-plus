# UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
"""Job queue with leases, implementation B (provenance: curated, see provenance.json).

A worker receives a job and holds a lease on that delivery for VISIBILITY
ticks. The receipt it gets back is the delivery number n. An ack or nack is
honoured only for the job's current delivery while its lease is live. When a
lease runs out, or a job is nacked, the job is visible again, unless it has
used up MAX_RECEIVES deliveries: then it goes to the dead-letter queue.
"""

MAX_RECEIVES = 3   # deliveries per job before dead-lettering
VISIBILITY = 2     # ticks a lease lasts


class Job:
    def __init__(self, name):
        self.name = name
        self.state = "queued"     # queued | leased | done | dead
        self.receives = 0         # deliveries so far
        self.deadline = 0         # tick at which the current lease runs out


class Queue:
    def __init__(self, log, jobs):
        self._log = log
        self.now = 0
        self.jobs = [Job(name) for name in jobs]

    def _find(self, name):
        for job in self.jobs:
            if job.name == name:
                return job
        raise KeyError(name)

    def _current(self, job, n):
        # The receipt must name the delivery the queue is still waiting on.
        return job.state == "leased" and job.receives == n

    def _returned(self, job):
        return "dead" if job.receives >= MAX_RECEIVES else "queued"

    def tick(self):
        self.now += 1
        for job in self.jobs:
            if job.state == "leased" and self.now >= job.deadline:
                # The worker went quiet, which is not the job's fault: give it
                # another try. A failing handler nacks, and nack counts.
                job.state = "queued"
                self._log({"op": "expire", "job": job.name, "to": job.state})

    def receive(self, worker):
        for job in self.jobs:
            if job.state == "queued":
                job.state = "leased"
                job.receives += 1
                job.deadline = self.now + VISIBILITY
                self._log({"op": "receive", "w": worker, "job": job.name, "n": job.receives})
                return job.name, job.receives
        return None

    def ack(self, worker, name, n):
        job = self._find(name)
        if self._current(job, n):
            job.state = "done"
            self._log({"op": "ack", "w": worker, "job": name, "n": n, "ok": True})
            return True
        self._log({"op": "ack", "w": worker, "job": name, "n": n, "ok": False})
        return False

    def nack(self, worker, name, n):
        job = self._find(name)
        if self._current(job, n):
            job.state = self._returned(job)
            self._log({"op": "nack", "w": worker, "job": name, "n": n, "ok": True, "to": job.state})
            return True
        self._log({"op": "nack", "w": worker, "job": name, "n": n, "ok": False})
        return False

    def settled(self):
        return all(job.state in ("done", "dead") for job in self.jobs)


def make(log, jobs):
    return Queue(log, jobs)
