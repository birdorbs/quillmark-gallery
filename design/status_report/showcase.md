~~~
$quill: status_report@0.1
$kind: main
title: Transfer Protection
health: at_risk
previous_health: on_track
summary: We make March 14 only if the 42 hold consoles are ordered by December 18. The supplier now needs eight weeks.
period_start: 2026-12-07
period_end: 2026-12-11
issued: 2026-12-11
decisions:
  - decision: Order the 42 hold consoles before the extension is signed, at a cost of $26,880
    owner: Lorna Beckett
    due: 2026-12-18
  - decision: Choose which two of the six transfer points open first
    owner: Devon Pryce
    due: 2027-01-08
workstreams:
  - name: Pilot routes
    health: done
    note: The hold rule is permanent on Routes 4, 11 and 27
    owner: Priya Raman
  - name: Prediction service
    health: on_track
    note: Timetables loaded for four of the six new points
    owner: Tomás Okafor
  - name: Location feed
    health: off_track
    note: Route 27 runs 20 seconds late; fix due December 16
    owner: Wen Castellane
  - name: Hold consoles
    health: at_risk
    note: Eight weeks to deliver 42 units, then four to fit them
    owner: Ingrid Halvorsen
  - name: Operator training
    health: on_track
    note: All eight sessions booked, the first on February 1
    owner: Amara Nwosu
milestones:
  - name: Hold rule made permanent on the pilot routes
    baseline: 2026-12-02
    forecast: 2026-12-02
    happened: true
  - name: Location feed corrected on Route 27
    baseline: 2026-12-11
    forecast: 2026-12-16
  - name: Hold consoles ordered
    baseline: 2026-12-04
    forecast: 2026-12-18
  - name: Predictions running at all six new points
    baseline: 2027-01-29
    forecast: 2027-01-29
  - name: Operators trained
    baseline: 2027-03-05
    forecast: 2027-03-05
  - name: Hold consoles fitted
    baseline: 2027-02-26
    forecast: 2027-03-12
  - name: Spring service change
    baseline: 2027-03-14
    forecast: 2027-03-14
budget:
  - item: Pilot on Routes 4, 11 and 27
    budget: 96400
    spent: 94310
    forecast: 94310
  - item: Preparation for the extension
    budget: 12000
    spent: 7850
    forecast: 12000
  - item: Extension, once signed
    budget: 115880
    spent: 0
    forecast: 115880
metrics:
  - name: Missed connections
    previous: 6.4
    current: 5.8
    unit: "%"
    better_when: lower
  - name: On-time departures
    previous: 90.9
    current: 90.4
    unit: "%"
    better_when: higher
  - name: Mean hold
    previous: 38
    current: 37
    unit: s
  - name: Route 27 feed delay
    previous: 6
    current: 20
    unit: s
    better_when: lower
highlights:
  - Sent Transit the $115,880 extension proposal
  - Traced the late positions to the December 9 modems
next_steps:
  - Return Route 27 to the old modems by December 16
  - Order the consoles, once approved, by December 18
risks:
  - risk: Consoles arrive too late to fit before March 14
    mitigation: Order early, and fit the busiest points first
    owner: Ingrid Halvorsen
  - risk: Winter running times upset the predictions
    mitigation: Check against real arrivals every week
    owner: Tomás Okafor
authors:
  - name: Ingrid Halvorsen
    role: Program Manager
    email: ingrid@systems.birdorbs.example
organization: Birdorbs Systems
logo:
  src: images/logo.png
  alt: Birdorbs Systems
prepared_for: Birdorbs Transit
number: SYS-SR-2026-31
marking: Client confidential
~~~
