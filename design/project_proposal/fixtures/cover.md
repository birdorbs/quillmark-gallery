~~~
$quill: project_proposal@0.1
$kind: main
title: Extending Transfer Protection
subtitle: The hold light at six more transfer points by March 14
summary: A rider who steps off a late bus finds the next one still waiting. On three routes this autumn, that cut missed connections by more than half. We propose it for six more points, all in service by March 14.
problem: |-
  On Routes 4, 11 and 27, a rider now misses 6 connections in 100, where a year ago it was 14. Everywhere else, nothing has changed. The six points in this proposal carry 4,615 transfers on a weekday, and a rider who misses one waits up to half an hour for the next bus.

  > People forgive us a late bus. They don't forgive us for pulling away while they are running across the platform.
  >
  > — Lorna Beckett, at the steering group of December 2

  On March 14 the new timetable makes many of these connections tighter. You asked us to protect them from the first day.
deliverables:
  - name: Six transfer points in service
    detail: Tested against real arrivals, live, and watched for three weeks.
    due: "2027-03-14"
  - name: Hold consoles on 42 buses
    detail: Fitted, tested on the road and under warranty for two years.
    due: "2027-03-12"
  - name: Trained operators
    detail: Eight sessions, and a one-page card to keep in the cab.
    due: "2027-03-05"
  - name: A report on the first weeks
    detail: Missed connections and departures on time, beside the pilot's.
    due: "2027-04-02"
schedule:
  - stage: Load and test the timetables
    starts: "2027-01-11"
    ends: "2027-01-29"
  - stage: Train the operators
    starts: "2027-02-01"
    ends: "2027-03-05"
  - stage: Fit the consoles
    starts: "2027-02-15"
    ends: "2027-03-12"
  - stage: Run two points early
    starts: "2027-03-01"
    ends: "2027-03-13"
  - stage: All six points go live
    ends: "2027-03-14"
  - stage: Watch, adjust and report
    starts: "2027-03-15"
    ends: "2027-04-02"
team:
  - name: Ingrid Halvorsen
    role: Program Manager
    detail: Runs the work and is your one point of contact. She ran the pilot.
  - name: Tomás Okafor
    role: Staff Engineer
    detail: Built the prediction service and tunes it for each new point.
  - name: Wen Castellane
    role: Security Engineer
    detail: Looks after the consoles and the location feed they depend on.
  - name: Priya Raman
    role: Director of Engineering
    detail: Answers for the result and reports to your steering group.
items:
  - description: Transfer points configured and tested
    detail: Ferry Terminal, Eastgate Mall, St. Brendan's Hospital, Canal Street, Technical College, and Northfield Park and Ride
    quantity: 6
    rate: 8500
  - description: Hold consoles, supplied and installed
    quantity: 42
    rate: 640
  - description: Operator training sessions
    quantity: 8
    rate: 1150
  - description: Project management, by the week
    quantity: 12
    rate: 2400
options:
  - description: Countdown displays for riders
    detail: Two at each point, showing that the bus will wait
    quantity: 12
    rate: 1350
  - description: Monthly results report, April to September
    quantity: 6
    rate: 950
price_note: The price is fixed and includes travel and delivery. No sales tax applies to the authority.
conditions: |-
  - **Payment.** We invoice as five milestones are met, the first when you sign the statement of work and the last when you accept the report. Each invoice is due in 30 days.

  - **Consoles.** We order them the day you accept. The supplier needs eight weeks, so to be ready by March 14 this offer closes on December 18.

  - **Changes.** Work beyond this proposal starts once we have both agreed its price in writing.

  - **Agreement.** The work falls under our Master Services Agreement of August 14, 2026. A statement of work follows in January.
issued: "2026-12-11"
valid_until: "2026-12-18"
number: BW-PR-2026-022
authors:
  - name: Ingrid Halvorsen
    role: Program Manager
    email: ingrid.halvorsen@brightwater.example
marking: Commercial in confidence
to:
  name: Lakeshore Transit Authority
  address: |
    1 Union Depot Plaza
    Port Calloway, WA 98011
  signer: Lorna Beckett
  signer_title: Chief Operating Officer
from:
  name: Brightwater Systems
  address: |
    410 Tidemark Street, Floor 6
    Port Calloway, WA 98013
  phone: (360) 555-0164
  signer: Priya Raman
  signer_title: Director of Engineering
cover_page: true
table_of_contents: true
~~~

# Keep the rule that worked

Nothing about the hold itself changes. A bus still waits no more than 90 seconds, one already three minutes late still never waits, and the operator still sees one light. We test each new point against a week of real arrivals first.

# Work around the service

We fit the consoles overnight, two or three buses at a time, so none misses its morning run. Operators train for one hour, between shifts.

# Open two points early

You choose two points to go live on March 1. Two weeks of watching them shows us what to correct before the other four open with the new timetable.
