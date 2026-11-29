<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
## Add a TLA+ model of newsletter preferences

**Summary.** This adds `MailPrefs.tla` and `MailPrefs.cfg`, a model of how the settings page and the preferences service agree on whether a user gets the newsletter. It is meant to back the bug report about users who unsubscribed and kept getting mail.

**What it models.** Each click on the toggle sends a request (`"sub"` or `"unsub"`) to the service. Requests travel on `link`, which is a queue, so a request can wait while the network is slow or the service is busy, and the user can keep clicking in the meantime. The service records the request it handles. `MaxClicks = 3` covers subscribe, unsubscribe and subscribe again.

**What I checked.** With `MaxClicks = 3`, TLC finds no violation of `TypeOK` or `ServiceAgrees` (once nothing is in flight, the service agrees with the user). Every action fires. Both witnesses are reached: `Subscribed`, and `ChangedMind`, a user who subscribed, unsubscribed and ended up unsubscribed.

**Conclusion.** The protocol itself cannot leave a user subscribed against their wishes, so the bug report is most likely a stale cache in the mailer. I'd suggest closing this side of the investigation and looking there next.
