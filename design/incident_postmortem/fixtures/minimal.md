~~~
$quill: incident_postmortem@0.1
$kind: main
title: Checkout returned errors
severity: sev_3
started: 2026-12-02T14:05
resolved: 2026-12-02T14:31
summary: A configuration change pointed checkout at an empty price list. We put the old configuration back.
actions:
  - action: Refuse to load a price list with no rows.
    owner: Payments team
~~~

The price list is rebuilt every hour. The new path was right, but the first rebuild had not run yet, and an empty list is a valid file.
