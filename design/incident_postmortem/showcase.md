~~~
$quill: incident_postmortem@0.1
$kind: main
title: The Hold Lights Went Dark
subtitle: Loss of arrival predictions in the morning peak
severity: sev_2
status: final
time_zone: PDT
started: 2026-10-06T06:41
detected: 2026-10-06T07:08
mitigated: 2026-10-06T07:49
resolved: 2026-10-06T10:02
services:
  - Prediction service
  - Hold console
authors:
  - name: Tomás Okafor
    role: Staff Engineer
    email: tomas@systems.birdorbs.example
  - name: Wen Castellane
    role: Security Engineer
    email: wen@systems.birdorbs.example
organization: Birdorbs Systems
logo:
  src: images/logo.png
  alt: Birdorbs Systems
issued: 2026-10-12
number: SYS-IR-2026-003
version: "1.0"
marking: Client confidential
summary: |
  On the morning of October 6 the prediction service lost the vehicle location feed, and the hold lights on all three pilot routes went dark. A certificate had expired in a service that reads it only when it starts. A restart brought the lights back. The service now reloads the certificate, and an alert watches for the silence that hid it.
impact: |
  For 68 minutes no bus on Routes 4, 11 or 27 was asked to wait for a late connection. About 130 riders tried to change buses. Nineteen missed their connection where eight would be usual, so the incident cost about 11 riders 24 minutes each.

  No bus was held needlessly, and safety was not affected.
timeline:
  - at: 2026-09-04T10:15
    event: The prediction service restarts for its last release before the pilot and loads a certificate valid until October 6.
  - at: 2026-09-06T02:00
    event: The renewal job writes a new certificate to disk. The running service does not read it.
  - at: 2026-10-06T06:00
    event: The certificate in use expires. The open connection to the feed carries on.
  - at: 2026-10-06T06:41
    event: The feed closes its connections for daily maintenance. The service tries to reconnect and is refused, and the hold lights go dark.
  - at: 2026-10-06T07:08
    event: An operator on Route 11 reports a dark light with a late bus in sight. The dispatcher pages the on-call engineer.
  - at: 2026-10-06T07:14
    event: The on-call engineer finds no alert and a healthy dashboard, and starts with the consoles.
  - at: 2026-10-06T07:26
    event: Restarting the console gateway changes nothing.
  - at: 2026-10-06T07:33
    event: The feed client's log shows `certificate expired`.
  - at: 2026-10-06T07:38
    event: The renewed certificate turns up on disk, a month old. A restart will load it.
  - at: 2026-10-06T07:45
    event: A second engineer approves the restart, as the rule for changes in the peak requires.
  - at: 2026-10-06T07:49
    event: The first of two instances restarts. Predictions and hold lights return on all three routes.
  - at: 2026-10-06T09:31
    event: The peak is over, and the second instance restarts.
  - at: 2026-10-06T10:02
    event: Both instances have run for half an hour without an error. The on-call engineer closes the incident.
contributing_factors:
  - The expiry check read the certificate on disk, which was valid, and not the one in use.
  - A dark light looks the same to an operator whether no bus is late or nothing is working.
  - The rule that asks for a second approval in the peak makes no exception for a service that is already down.
went_well:
  - With no predictions the consoles did nothing, so no bus waited needlessly.
  - The dispatcher paged the right team on the first try.
went_badly:
  - An operator noticed before our monitoring did, after 27 minutes.
  - The dashboard showed a healthy service and sent the first 20 minutes of work to the wrong place.
got_lucky:
  - The new certificate was already on disk. The feed's owner takes a working day to issue one.
actions:
  - action: Reload the certificate when its file changes.
    type: prevent
    owner: Tomás Okafor
    due: 2026-10-16
    state: done
  - action: Alert when the service makes no prediction for two minutes in service hours.
    type: detect
    owner: Tomás Okafor
    due: 2026-10-16
    state: done
  - action: Check the expiry of the certificate in use, not the one on disk.
    type: detect
    owner: Wen Castellane
    due: 2026-10-30
    state: in_progress
  - action: Let the on-call engineer restart a service that is down without a second approval.
    type: process
    owner: Priya Raman
    due: 2026-10-23
    state: open
  - action: Show "No predictions" on the console instead of a dark light.
    type: mitigate
    owner: Ingrid Halvorsen
    due: 2026-11-20
    state: open
~~~

The prediction service read its client certificate once, when it started. The certificate it had loaded on September 4 ran out at 06:00 on October 6, and the vehicle location feed refused the next connection (@lst:log).

```text
06:41:07 feed: connection closed by peer (daily maintenance)
06:41:09 feed: handshake refused: certificate expired
               (notAfter=2026-10-06T13:00:00Z)
06:41:09 predict: 0 vehicles, serving empty results
```

: The prediction service's log at the start of the incident. {#lst:log}

Renewal itself had worked. A job wrote a new certificate to disk on September 6, thirty days before the old one ran out, but nothing told the running service. Until this autumn weekly releases had restarted it often enough to hide the gap. The release freeze for the pilot was the first time it ran for more than thirty days.

# Why nothing alerted

When the service has no prediction for a stop, it answers with an empty list and reports success. That is right for one stop with no bus near it. It also means that a service with no predictions at all looks healthy: the alert watches the rate of failed requests, which stayed at zero throughout.
