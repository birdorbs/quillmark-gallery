~~~
$quill: incident_postmortem@0.1
$kind: main
title: A Full Disk Left Every Sign, Console and Hold Light Working from Locations That Were Up to Six Hours Old Through the Last Weekend Before the Pilot
subtitle: Loss of writes to the vehicle location history, stale predictions on every route, and a day and a half without a working standby
severity: sev_1
status: in_review
time_zone: Pacific time (UTC−7)
started: 2026-08-28T22:47
detected: 2026-08-29T00:04
mitigated: 2026-08-29T05:12
resolved: 2026-08-30T11:05
services: [Vehicle location history, Prediction service, Hold console, Signs at stops, Rider app, "Dispatchers' screen"]
authors:
  - { name: Maximilian Aurelius Featherstonehaugh, role: "Database Engineer, Real-Time Operations", email: m.featherstonehaugh@brightwater.example }
  - { name: Tomás Okafor, role: Staff Engineer, email: tomas.okafor@brightwater.example }
  - { name: Wen Castellane, role: Security Engineer, email: wen.castellane@brightwater.example }
  - { name: Ingrid Halvorsen, role: Program Manager, email: ingrid.halvorsen@brightwater.example }
  - { name: Priya Raman, role: Director of Engineering, email: priya.raman@brightwater.example }
  - { name: Amara Nwosu, role: "Bus Operations Superintendent, Lakeshore Transit Authority", email: amara.nwosu@lakeshoretransit.example }
  - { name: Søren Kjærgaard }
  - { name: Ngozi Adeyemi, role: Site Reliability Engineer }
organization: Brightwater Systems, Real-Time Operations and Vehicle Location Group
issued: 2026-09-03
number: BW-IR-2026-002-LOCATION-HISTORY
version: "Draft 3"
marking: Client confidential. Not for distribution before the review.
summary: |
  The disk that holds the location history filled up late on a Friday. The prediction service went on answering from memory, so for more than six hours signs and consoles showed buses where they had been, not where they were. The database moved to a larger disk before the first morning service.

  The standby could not follow the move and had to be rebuilt, which kept the incident open until Sunday. The disk, the alert and the cleanup job have been fixed. How riders are told is still to be agreed.
impact: |
  Every route was affected for its last two hours of service on Friday night. Signs were wrong by up to 73 minutes at the last departure.

  | Who | How many | What they saw |
  | :--- | ---: | :--- |
  | Riders waiting at a stop with a sign | about 2,150 | Departures that had already happened |
  | Riders using the app | 418 | The same, without a warning |
  | Buses held for a connection that had left | 27 | A wait of up to 90 seconds |
  | Riders on those buses | 191 | The same wait |

  : People and buses affected between 22:47 and 01:10, when service ended. {#tbl:affected}

  No location was lost for good: the buses keep a day of their own positions, and these were loaded on Monday. Safety was not affected.
timeline:
  - at: 2026-09-01T10:00
    event: "The review is held with the dispatchers, the hosting provider and the authority."
  - at: 2026-08-30T11:05
    event: "The standby is in step. The incident is closed."
  - at: 2026-08-30T08:30
    event: "The standby is rebuilt from the new primary."
  - at: 2026-08-29T14:20
    event: "Replication to the standby fails: the copy left its position behind. The incident stays open."
  - at: 2026-08-29T09:00
    event: "The cleanup job is switched on. It starts to delete 41 days of location history."
  - at: 2026-08-29T06:15
    event: "The morning supervisor confirms holds at Harbor Street and Mill Road."
  - at: 2026-08-29T05:30
    event: "Hold lights are turned back on, route by route."
  - at: 2026-08-29T05:12
    event: "The copy is complete and the database starts. Predictions are current again, checked against 20 buses leaving the depot."
  - at: 2026-08-29T03:55
    event: "The signs are switched to the timetable for the start of service."
  - at: 2026-08-29T02:50
    event: "The new disk is attached. Copying begins at 180 MB a second, which will take a little over two hours."
  - at: 2026-08-29T02:25
    event: "The approver is reached through the program manager."
  - at: 2026-08-29T01:40
    event: "The provider's support line answers. The request needs an approver whose number on file is out of date."
  - at: 2026-08-29T01:05
    event: "A larger disk is requested from the hosting provider."
  - at: 2026-08-29T00:41
    event: "The disk is full again."
  - at: 2026-08-29T00:35
    event: "Deleting old temporary files frees 2 GB. Writes resume and fill it within six minutes."
  - at: 2026-08-29T00:22
    event: "The database log shows `No space left on device` since 22:47."
  - at: 2026-08-29T00:10
    event: "The on-call engineer turns hold lights off on all routes from the dispatcher's screen."
  - at: 2026-08-29T00:04
    event: "The night supervisor compares two signs with the buses on the street, finds both wrong and declares an incident. The on-call engineer is paged, and the database engineer a minute later."
  - at: 2026-08-28T23:52
    event: "The dispatcher asks the control room whether the signs are right."
  - at: 2026-08-28T23:31
    event: "A rider at Union Depot writes that the sign shows a bus that went by a quarter of an hour ago."
  - at: 2026-08-28T23:15
    event: "Holds are granted for buses that have already left. Three buses wait the full 90 seconds for nobody."
  - at: 2026-08-28T22:58
    event: "Predictions are ten minutes old."
  - at: 2026-08-28T22:47
    event: "The disk is full. The database refuses writes and the prediction service starts to answer from memory, with locations that grow older by the second. Nothing on the consoles shows it, since a prediction carries no age and an old one looks just like a new one."
  - at: 2026-08-27T21:10
    event: "The disk reaches 90%. The alert goes to a channel that was archived in July."
  - at: 2026-08-19T03:00
    event: "The nightly cleanup is switched off for a migration test and is not switched on again. The runbook for the test ends one step earlier."
  - at: 2026-08-12T16:20
    event: "A capacity review recommends a larger disk for the location history by the end of September. The ticket is filed without a date."
contributing_factors:
  - "The alert at 90% was sent to a channel that had been archived. Sending to it reported success."
  - "The cleanup was off because the runbook that switched it off did not end by switching it on."
  - "Predictions carried no age, so nothing downstream could tell an old one from a new one, and each system trusted the one before it."
  - "The capacity ticket had no date and no owner, and nothing in our planning looks at tickets without a date."
  - "The provider's list of approvers had not been checked since the contract was signed."
went_well:
  - "The night supervisor went out and looked, which settled in ten minutes what the dashboards could not."
  - "Hold lights could be turned off from one screen."
  - "The signs were on the timetable before the first morning bus."
went_badly:
  - "Seventy-seven minutes passed before anyone knew, although a rider had told us after 44."
  - "Freeing a little space cost 19 minutes and did not help."
  - "It took 45 minutes to find someone who could approve a disk."
  - "Nobody was sure whether the standby could be trusted, so it was not tried."
got_lucky:
  - "It was the last weekend before the pilot. A week later the same fault would have held buses all evening."
  - "The buses kept their own positions for a day."
actions:
  - action: "Send every alert to the on-call rotation, and refuse to save an alert whose channel does not exist."
    type: prevent
    owner: "Wen Castellane"
    due: 2026-09-04
    state: done
  - action: "Give each prediction an age, and show none older than 60 seconds."
    type: mitigate
    owner: "Tomás Okafor"
    due: 2026-09-07
    state: done
  - action: "Alert at 80% of the disk, with an estimate of the day it will be full."
    type: detect
    owner: "Maximilian Featherstonehaugh"
    due: 2026-09-11
    state: done
  - action: "Alert when the newest location is more than 30 seconds old, whatever the cause."
    type: detect
    owner: "Tomás Okafor"
    due: 2026-09-11
    state: done
  - action: "Add \"switch the cleanup on again\" to the migration runbook, and a check that fails when it has been off for a day."
    type: prevent
    owner: "Database team"
    due: 2026-09-18
    state: done
  - action: "Keep two approvers on file with the hosting provider and test the numbers every quarter."
    type: process
    owner: "Ingrid Halvorsen"
    due: 2026-09-18
    state: in_progress
  - action: "Rehearse replacing a full disk, with the standby."
    type: mitigate
    owner: "Database team"
    due: 2026-10-30
    state: in_progress
  - action: "Move location history older than a week off the primary."
    type: prevent
    owner: "Priya Raman"
    due: 2026-11-27
    state: open
  - action: "Agree with the authority who tells riders, and how soon."
    type: process
    owner: "Lorna Beckett"
    due: 2026-10-16
    state: open
  - action: "Decide whether the night supervisor may turn hold lights off without calling an engineer."
    type: process
    owner: ""
    state: open
~~~

The location history grows by about 6 GB a day, and a nightly job deletes what is older than 90 days. With the job off, the disk had nine days left (@eq:days).

$$\frac{\text{free}}{\text{growth}} = \frac{56\ \text{GB}}{6.1\ \text{GB a day}} \approx 9.2\ \text{days}$$ {#eq:days}

## Why the service did not stop

It is written to survive a short loss of the database, by answering from the last locations it holds. Nobody had decided how long "short" is.

```python
def locations(self):
    try:
        self.cache = self.db.latest()
    except DatabaseError:
        log.warning("using cached locations")
    return self.cache
```

: The fallback, as it was. It has no limit. {#lst:cache}

## Why the standby could not take over

- It had followed the primary until 22:47 and held the same full disk.
- Copying to the new disk changed the primary's identity, and the standby refused to follow it.
