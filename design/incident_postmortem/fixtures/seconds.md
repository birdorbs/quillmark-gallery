~~~
$quill: incident_postmortem@0.1
$kind: main
title: Signs Showed No Times
severity: sev_3
status: in_review
time_zone: UTC
started: 2026-12-29T10:00:40
detected: 2026-12-29T10:01:20
mitigated: 2026-12-29T10:07
resolved: 2026-12-29T10:07
issued: 2026-12-30
organization: Brightwater Systems
services: [Signs at stops]
timeline:
  - at: 2026-12-29T10:00:10
    event: A deployment begins.
  - at: 2026-12-29T10:00:40
    event: The first sign goes blank.
  - at: 2026-12-29T10:01:05
    event: Every sign on Route 27 is blank.
  - at: 2026-12-29T10:01:20
    event: The alert for blank signs fires.
  - at: 2026-12-29T10:07
    event: The deployment is rolled back and the signs show times again.
  - at: 2026-12-29T10:07
    event: The on-call engineer closes the incident.
actions:
  - action: Deploy to one sign first and wait a minute.
    type: prevent
    owner: Tomás Okafor
    due: 2027-01-08
  - action: Show the timetable when there is no prediction.
    type: mitigate
~~~

The new version asked for a field that the prediction service does not send yet.
