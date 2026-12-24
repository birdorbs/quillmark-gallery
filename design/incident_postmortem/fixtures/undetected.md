~~~
$quill: incident_postmortem@0.1
$kind: main
title: Nightly Exports Stopped
severity: sev_4
status: draft
started: 2026-11-28T23:30
mitigated: 2026-12-03T09:12
issued: 2026-12-04
organization: Brightwater Systems
impact: Five nightly files of transfer counts were not written. Nobody had asked for them.
timeline:
  - at: 2026-11-28T18:02
    event: The export account's password is changed on schedule.
  - event: The change is recorded in the wrong place, some time that evening.
  - at: 2026-12-03T09:00
    event: An analyst asks where November's last files are.
went_badly:
  - No alert covers a file that never arrives.
got_lucky:
  - The counts are kept for 90 days, so every file could be written again.
~~~
