~~~
$quill: design_doc@0.1
$kind: main
title: A Budget for Holds
subtitle: Keeping one held bus from delaying the next
authors:
  - { name: Tomás Okafor, role: Staff Engineer, email: tomas@systems.birdorbs.example }
organization: Birdorbs Systems
logo:
  src: images/logo.png
  alt: Birdorbs Systems
status: in_review
review_by: 2026-12-18
reviewers:
  - { name: Priya Raman, role: Director of Engineering, state: approved, reviewed: 2026-12-14 }
  - { name: Wen Castellane, role: Security Engineer, state: changes_requested, reviewed: 2026-12-15 }
  - { name: Amara Nwosu, role: Birdorbs Transit, state: approved, reviewed: 2026-12-15 }
  - { name: Devon Pryce, role: Birdorbs Transit, state: pending }
issued: 2026-12-07
updated: 2026-12-15
number: SYS-DD-2026-011
version: "0.3"
summary: |
  A bus that waits for a late connection becomes late itself, and the next bus waits for it. We propose that every hold draw on a budget of 120 seconds that travels with the delay, so no chain of holds costs any trip more than that.

  Please accept the budget and its ledger before work starts.
context: |
  No pilot route connects with another. The six transfer points added in March change that: one late bus can hold three others in turn (@fig:chain).

  ![Bars of the delay each bus takes on. Deciding alone, Routes 14, 27 and 11 leave 88, 158 and 214 seconds late. With a budget only Route 14 is held, for 88 seconds.](images/chain.png)

  : One late bus on Route 4, replayed. Pale bars are delay passed on by the bus before. {#fig:chain}

  The rule itself works. It took missed connections from 14.3% to 6.0% of 61,699 transfers, with a mean hold of 37 seconds, and riders noticed. The question is how to keep that result when the routes meet, without asking the riders already on a bus to pay for every connection down the line.
goals:
  - No chain of holds delays any trip by more than 120 seconds.
  - Missed connections stay under 7% across the ten transfer points.
  - A console that loses its connection never asks a bus to wait.
  - Every decision can be explained afterwards from stored data.
non_goals:
  - Choosing between two connections that compete for one bus.
  - Changing the 90-second limit on a single hold.
risks:
  - risk: The ledger is unreachable in the evening peak, and no bus is asked to wait.
    severity: medium
    mitigation: Buses run to the timetable, as they did before the pilot. An alert fires after 60 seconds, and the database fails over within two minutes.
  - risk: Operators see fewer lights than in the pilot and stop trusting the console.
    severity: medium
    mitigation: The console shows "No hold" when it refuses one, and the eight training sessions cover why.
  - risk: A clock that drifts on one bus makes its delay look longer than it is.
    severity: low
    mitigation: The service uses the time it received a location, never the time the bus reports.
rollout:
  - stage: Shadow mode at the four pilot points. Decisions are logged, and the lights still follow the old rule.
    starts: 2027-01-18
    done_when: Ten weekdays pass with no charge above 120 seconds.
  - stage: Live on Routes 4, 11 and 27.
    starts: 2027-02-08
    done_when: Missed connections stay under 7% for two weeks.
  - stage: Live at the six new transfer points, with the spring service change.
    starts: 2027-03-14
    done_when: The steering group has reviewed the first 30 days.
rollback: The setting `hold_policy` goes back to `fixed`, at one transfer point or at all of them. Consoles follow within a minute, and no data has to be changed.
open_questions:
  - question: How long do we keep `hold_decision`? Birdorbs Transit deletes location data after 90 days, and a year would let us compare winters.
    owner: Wen Castellane
    due: 2026-12-18
  - question: Should the dispatcher see refused holds as they happen, or only in the monthly report?
    owner: Amara Nwosu
    due: 2027-01-08
~~~

Every trip starts the day with a budget for holds, and every hold is charged to it. The light comes on only if the prediction service grants the hold:

```text
┌─────────┐  may I hold?   ┌────────────┐  add the hold  ┌────────┐
│ Console │ ─────────────► │ Prediction │ ─────────────► │ Ledger │
│         │ ◄───────────── │  service   │ ◄───────────── │        │
└─────────┘ yes, for 90 s  └────────────┘ within budget  └────────┘
```

# The budget {#sec:budget}

When an outbound bus holds for $h$ seconds, it takes on the larger of its own charge $c_o$ and the inbound bus's charge $c_i$, plus the hold itself. The service grants the hold only if the result stays within the budget $B$:

$$c_o' = \max(c_o,\, c_i) + h \le B$$ {#eq:charge}

So $c_o'$ is the total hold along the longest chain that ends at the outbound bus, and capping that one number caps every chain. A bus that makes up time gets its budget back, since its charge is never more than its current delay.

We set $B$ to 120 seconds, the longest hold Birdorbs Transit's service standards allow. @tbl:replay compares it with today's rule and with a tighter budget.

| Rule | Missed connections | Longest chain | Trips over 2 min late |
| :--- | ---: | ---: | ---: |
| Fixed 90 seconds | 6.2% | 214 s | 37 a day |
| **Budget of 120 seconds** | **6.6%** | **120 s** | **0** |
| Budget of 90 seconds | 8.1% | 90 s | 0 |

: Three rules replayed on October's 22 weekdays with the spring timetable. {#tbl:replay}

# The ledger {#sec:ledger}

Charges live in one table, `hold_ledger`, with a row for each trip and service day. Two inbound buses can ask the same outbound bus to wait at the same moment, so a grant is a compare-and-set on the row's revision (@lst:grant). If no row changes, another grant got there first; the service reads the new charge and tries once more, then refuses.

```sql
UPDATE hold_ledger
   SET charge_s = :new_charge,
       revision = revision + 1
 WHERE service_day = :day
   AND trip_id     = :outbound
   AND revision    = :seen;
```

: Granting a hold. The service has already checked `:new_charge` against the budget. {#lst:grant}

Each request is also written to `hold_decision` with its inputs and its answer, granted or refused. That is the record G4 asks for.

# The console

A grant is a lease. The light goes out when the inbound bus opens its doors or when the lease ends, after 90 seconds at most, so a lost message cannot strand a bus. A console that hears nothing within two seconds of asking shows no light, and the operator leaves on time.

~~~
$kind: alternative
title: Keep the rule as it is
why_not: Thirty-seven trips a day would run more than two minutes late, most of them in the evening peak. It fails G1, and Birdorbs Transit's standards with it.
~~~

The fixed limit of 90 seconds is simple, every operator already knows it, and it misses the fewest connections of the rules we could ship by March. Doing nothing also costs nothing.

~~~
$kind: alternative
title: Solve for the whole network at once
why_not: It needs a solver on call every 30 seconds in service hours, and nobody could tell an operator why their light came on (G4). The gain over the budget is 0.8 points, and it can replace the budget later behind the same ledger.
~~~

A central optimizer could weigh every hold in the network against every other, 30 seconds ahead, and pick the set that saves riders the most time. In the replay it did best of all, with 5.8% of connections missed and no chain over 120 seconds.

~~~
$kind: alternative
title: Let the dispatcher decide
why_not: The ten transfer points will ask about 400 times on a weekday, often several times in one minute. A light that waits for a person comes on after the bus has gone.
~~~

A dispatcher sees the whole network and knows things no feed does, such as a school trip on the last bus. The consoles already have a channel to the control room.
