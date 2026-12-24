~~~
$quill: incident_postmortem@0.1
$kind: main
title: Cards Were Refused over the New Year
severity: sev_1
status: final
time_zone: America/Argentina/Buenos_Aires
started: 2026-12-31T21:40
detected: 2026-12-31T22:05
mitigated: 2027-01-01T03:15
resolved: 2027-01-02T11:00
services: [Card payments]
authors:
  - { name: Hubert Blaine Wolfeschlegelsteinhausenbergerdorff, role: Night shift, email: "hubert.o'wolfeschlegelsteinhausenbergerdorff@informatics.uni.example" }
issued: 2027-01-08
summary: A list of card issuers ran out at the end of the year, and every shop on it refused cards.
actions:
  - { action: Warn a month before the list runs out., type: detect, owner: Payments team, due: 2027-02-01 }
~~~

The list held one date for all of its entries, and nobody was told when it came near.
