~~~
$quill: design_doc@0.1
$kind: main
title: Running the Prediction Service in Two Regions, So That Losing One Data Center Never Leaves a Bus Without an Answer or an Operator Without a Hold Light
subtitle: Leader leases, one-way replication and a rehearsed failover for the prediction service, the hold console and everything that reads a predicted arrival time from them today
authors:
  - name: "Dimitra Papadopoulou-Vandenberghe"
    role: "Principal Engineer, Real-Time Systems and Vehicle Location"
    email: "dimitra.papadopoulou-vandenberghe@brightwater.example"
  - name: "Tomás Okafor"
    role: "Staff Engineer"
    email: "tomas.okafor@brightwater.example"
  - name: "Priya Raman"
    role: "Director of Engineering"
    email: "priya.raman@brightwater.example"
  - name: "Wen Castellane"
    role: "Security Engineer"
    email: "wen.castellane@brightwater.example"
  - name: "Ingrid Halvorsen"
    role: "Program Manager"
    email: "ingrid.halvorsen@brightwater.example"
  - name: "Maximilian Aurelius Featherstonehaugh"
    role: "Database Engineer"
  - name: "Ngozi Adeyemi"
    email: "ngozi.adeyemi@brightwater.example"
  - name: "Søren Kjærgaard"
organization: Brightwater Systems, Real-Time Operations and Vehicle Location Group
status: in_review
review_by: 2026-12-18
reviewers:
  - name: "Lorna Beckett"
    role: "Chief Operating Officer, Lakeshore Transit Authority"
    state: "approved"
    reviewed: 2026-12-10
  - name: "Devon Pryce"
    role: "Director of Service Planning, Lakeshore Transit Authority"
    state: "changes_requested"
    reviewed: 2026-12-11
    note: "Name the people who may start a failover outside office hours, and say who tells the dispatchers that it has happened."
  - name: "Amara Nwosu"
    role: "Bus Operations Superintendent"
    state: "pending"
  - name: "Bartholomew Szczepański-Whitcombe"
    role: "Regional Data Center Operations and Business Continuity"
    state: "approved"
    reviewed: 2026-12-13
  - name: "Yuki Tanaka"
    role: "Site Reliability Engineer"
    state: "changes_requested"
    reviewed: 2026-12-14
  - name: "Oluwaseun Balogun"
    role: "Network Engineer"
    state: "pending"
  - name: "Hannah Weiß"
    role: "Data Protection Officer"
    state: "approved"
    reviewed: 2026-12-16
  - name: "Rafael Domínguez"
    role: "Mobile Engineer"
    state: "changes_requested"
    reviewed: 2026-12-17
  - name: "Mei-Ling Zhao"
    state: "pending"
  - name: "Patrick O’Sullivan"
    role: "Dispatcher"
    state: "approved"
    reviewed: 2026-12-19
  - name: "Leila Haddad"
    role: "Accessibility Lead"
    state: "changes_requested"
    reviewed: 2026-12-20
  - name: "Joanna Kowalczyk"
    role: "Legal Counsel"
    state: "pending"
issued: 2026-09-30
updated: 2026-12-21
number: BW-DD-2026-012-REGIONAL-FAILOVER
version: "Draft 14, rev. B"
marking: Client confidential. Not for distribution before the vote.
summary: |
  The prediction service runs in one data center. When that center lost power for 52 minutes in August, every hold light in the network went dark and every sign fell back to the timetable. We propose to run the service in two regions, with one leading and the other following, and to move the lead by hand or by lease in under 30 seconds.

  The design costs $3,900 a month, which is $1,100 more than today. It changes no address a consumer uses, and it can be rolled out without a night closure.

  We ask reviewers to settle three things:

  - whether one region leads, or both answer at once;
  - whether a failover may start without a person;
  - who rehearses it, and how often.
context: |
  Every prediction starts as a vehicle location. The feed delivers about 210 of them a second at the peak, and the service turns each into arrival times for the stops ahead. Consoles, signs, the rider app and the dispatchers' screen all read the result.

  ## What happened in August

  Power failed at 16:42 on August 19. The standby database was 11 minutes behind, nobody had started from it before, and the runbook named a server that had been retired.

  | Time | What was lost |
  | :--- | :--- |
  | 16:42 | Predictions, hold lights and signs |
  | 16:55 | Location history, eleven minutes of it |
  | 17:34 | Nothing further; service restored |

  : The outage of August 19. {#tbl:august}

  ## What has changed since

  The runbook is correct now, and the standby is under a minute behind. Starting from it still takes a person, a password and about a quarter of an hour.
goals:
  - "Losing either region stops no service: predictions continue within 30 seconds, and no console shows a stale time as if it were current, in peak service hours or outside them."
  - "No prediction is older than 20 seconds when a console reads it, measured at the console and not at the server."
  - "A region can be taken out of service for maintenance on a weekday."
  - "The two regions never give the same bus two different answers for longer than one location update."
  - "Every consumer keeps the address it has today."
  - "Monthly running cost stays under $4,200."
  - "An engineer who has never seen the system can move traffic by following one page."
  - "Location history is written once and only once."
  - "Nothing about a rider leaves the region it was recorded in."
  - "The design supports 40 transfer points without change."
  - "A failed deployment reaches at most one region."
  - "Recovery is rehearsed every quarter, in service hours."
non_goals:
  - "Surviving the loss of both regions at once."
  - "Replacing the vehicle location feed or its supplier, whose contract runs to June 2028 and which has its own continuity plan."
  - "Lower latency. Twenty seconds is enough for every use we know of."
  - "Running in a third region."
risks:
  - risk: "The two regions’ clocks drift apart."
    severity: "low"
    mitigation: "Both take time from the same source, and an alert fires at 200 ms."
  - risk: "Both regions believe they lead, and each grants a hold for the same bus. The bus waits twice, and riders see two different departure times on the sign and in the app until the next update."
    severity: "high"
    mitigation: "The lease in the lock table is the only source of leadership. A region that cannot renew it stops granting within 10 seconds, which is shorter than the 15 seconds the other waits before taking it."
  - risk: "Replication falls behind in the evening peak."
    severity: "medium"
    mitigation: "Consumers see the age of every prediction, and one older than 20 seconds is not shown."
  - risk: "A bad configuration is pushed to both regions."
    severity: "high"
    mitigation: "Deployments go to one region and wait an hour for the other."
  - risk: "`failover.sh` is run by mistake."
    severity: "medium"
    mitigation: "It asks for the region’s name and prints what will happen first."
  - risk: "Costs rise with traffic between the regions."
    severity: "low"
    mitigation: "Accepted. At today’s volume it is $90 a month."
  - risk: "A certificate expires in the standby region, where nobody notices."
    severity: "medium"
    mitigation: "Certificates renew at 30 days, and the standby is checked from outside every minute."
  - risk: "Quarterly rehearsals are skipped when the team is busy."
    severity: "low"
    mitigation: "The date is in the operations calendar and the steering group sees the result."
rollout:
  - stage: "Replicate the database to the second region. No traffic moves."
    starts: 2027-01-18
    done_when: "Replication lag stays under two seconds for five weekdays, the evening peaks included."
  - stage: "Run the prediction service in both regions, the second one answering nobody."
    starts: 2027-02-01
    done_when: "The two agree on 99.9% of predictions."
  - stage: "Send one console in ten to the second region."
    starts: 2027-02-15
    done_when: "No operator reports a difference."
  - stage: "Send every College Hill console to it."
    starts: 2027-02-22
    done_when: "One full week of service."
  - stage: "Fail over at night."
    starts: 2027-03-02
    done_when: "Predictions resume within 30 seconds."
  - stage: "Fail over at noon on a weekday."
    starts: 2027-03-09
    done_when: "The same, and the dispatchers do not notice."
  - stage: "Serve the spring service change from both regions."
    starts: 2027-03-14
    done_when: "30 days without an incident."
  - stage: "Retire the old standby."
    done_when: "The bill shows it."
rollback: |
  Until stage 7, set `leader = east` in both regions and stop the western service. Consumers move within one update.
  After stage 7, do the same and then restore the old standby from the nightly copy, which takes about two hours.
open_questions:
  - question: "Which region leads by default? The eastern one is closer to the feed’s supplier; the western one is cheaper to run and closer to most of the people who would have to repair it."
    owner: "Tomás Okafor"
    due: 2026-12-18
  - question: "Do we page someone when a failover succeeds?"
    owner: "Yuki Tanaka"
    due: 2026-12-18
  - question: "Is 90 days of history enough in the standby?"
  - question: "Who may start a failover outside office hours?"
    owner: "Bartholomew Szczepański-Whitcombe"
    due: 2027-01-08
  - question: "Does the data protection agreement name the regions?"
    owner: "Hannah Weiß"
    due: 2027-01-15
  - question: "Should consoles choose a region themselves?"
    owner: "Rafael Domínguez"
table_of_contents: true
~~~

One region leads. It reads the feed, writes predictions and answers requests. The other follows: it receives everything the leader writes, runs the same code and answers nobody until it holds the lease. @tbl:august shows why a passive copy was not enough.

## Leadership {#sec:lease}

A region leads while it holds a lease, a row in a small table replicated by consensus across three sites. The lease lasts 15 seconds and is renewed every 5.

```python
def renew(lease, region, now, length=timedelta(seconds=15)):
    """Hold the lease or take it once the old holder's has run out, with skew."""
    if lease.holder == region or lease.expires + SKEW < now:
        term = lease.term + (lease.holder != region)
        return lease.replace(holder=region, expires=now + length, term=term)
    raise NotLeader(lease.holder)
```

: Renewing the lease. `SKEW` is the largest clock difference we tolerate, 200 ms. {#lst:renew}

### Fencing

Every write carries the lease's term, and the database refuses a term lower than the last it saw. A leader that was paused and wakes up late can therefore do no harm.

#### Consoles

A console also remembers the highest term it has seen and ignores a grant from a lower one.

### How long a failover takes

With a lease of length $L$, a renewal every $r$ seconds, a skew of $s$ and a start-up time of $u$, the network is without a leader for at most

$$T = L + s + r + u = 15 + 0.2 + 5 + 6 = 26.2\ \text{s},$$ {#eq:gap}

which @eq:gap keeps under the 30 seconds of G1. The mean is nearer $T - r/2$.

## Replication {#sec:replication}

| Data | Direction | Method | Lag at the peak | If it is lost | Kept for |
| :--- | :--- | :--- | ---: | :--- | ---: |
| Vehicle locations | Both read the feed | None needed | 0 s | Next update, 5 s later | 90 days |
| Predictions | Leader to follower | Log shipping | 0.8 s | Recomputed from locations | 1 day |
| `hold_ledger` | Leader to follower | Synchronous | 0.1 s | No hold is granted | 90 days |
| `hold_decision` | Leader to follower | Log shipping | 0.8 s | Gap in the monthly report | 1 year |
| Configuration | Repository to both | Deployment | One hour | Last good copy is used | Always |

: What is copied between the regions, and how. {#tbl:copies}

1. The follower applies the log in order.
2. It compares a checksum every minute.
   - A mismatch raises an alert.
   - Three in a row take it out of service.
3. It reports its lag, which the dispatchers' screen shows.

> We don't need it to be clever. We need to know which one is telling the truth.
>
> — Dispatcher, at the debrief of September 2

## Security {#sec:security}

Traffic between the regions is encrypted and both ends present a certificate. No rider data crosses: the counters' totals stay where they were recorded, as the agreement with the authority requires.[^dpa]

[^dpa]: Data processing agreement of March 2025, schedule 2. It names the state and not the data center.

~~~
$kind: alternative
title: Answer from both regions at once
why_not: "It breaks G4 as it stands, and the rule that would repair it is harder to explain than the outage was."
~~~

Two leaders would halve the time a console waits and make failover invisible. Each region would compute its own predictions, and consumers would take whichever arrived first.

## What it would need

A rule for disagreement. In a test on October's data the two regions differed on 1.4% of predictions, for a median of 11 seconds, because they saw the feed in a different order.

~~~
$kind: alternative
title: A warm standby in the same region
why_not: "The August failure took the whole site, standby included. Five minutes is also ten times what G1 allows."
~~~

This is today's arrangement with better tooling. It costs nothing more, and a rehearsed team could start from it in about five minutes.

~~~
$kind: alternative
title: Move to a managed streaming service whose supplier promises the availability we would have to build
why_not: "G6 caps the cost at $4,200. We would still have to write the fencing in @sec:lease, since the hold ledger is ours."
~~~

The supplier runs in three regions and has a contract to match.

| Volume | Monthly cost |
| :--- | ---: |
| Today | $6,100 |
| 40 transfer points | $9,800 |

~~~
$kind: alternative
title: Let the consoles decide
why_not: "Each console would decide from an old picture of the network, which is the fault G2 is there to prevent."
~~~

Each console could fall back to the old 90-second rule when it hears nothing.

~~~
$kind: alternative
title: Do nothing
why_not: "It fell in the evening peak. The authority has said that a second one would end the extension."
~~~

One outage of 52 minutes in three years is an availability of 99.997%, and many systems do worse.
