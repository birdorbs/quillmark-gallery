~~~
$quill: report@0.1
$kind: main
title: Holding the Connection
subtitle: Results of the transfer-protection pilot on Routes 4, 11 and 27
authors:
  - name: Priya Raman
    role: Director of Engineering
    email: priya.raman@brightwater.example
  - name: Tomás Okafor
    role: Staff Engineer
    email: tomas.okafor@brightwater.example
  - name: Ingrid Halvorsen
    role: Program Manager
    email: ingrid.halvorsen@brightwater.example
organization: Brightwater Systems
prepared_for: Lakeshore Transit Authority
issued: "2026-11-20"
number: BW-TR-2026-014
version: "1.0"
status: final
marking: Client confidential
summary: |-
  For eight weeks in autumn 2026, buses on three Lakeshore routes were allowed to wait up to 90 seconds at four transfer points when a connecting bus was running late. Missed connections fell from 14.3% of attempted transfers to 6.0%, at a cost of less than one percentage point of on-time departures.

  We recommend making the rule permanent on the pilot routes and extending it to six more transfer points before the spring service change.
references: |
  @techreport{lta2025survey,
    author = {{Lakeshore Transit Authority}},
    title = {2025 Rider Survey: Summary of Findings},
    institution = {Lakeshore Transit Authority},
    address = {Port Calloway},
    year = 2025
  }
  @article{hadley2019holding,
    author = {Hadley, Ruth and Osei, Kwame},
    title = {Holding Strategies for Timed Transfers: A Review},
    journal = {Review of Public Transport Operations},
    volume = 12,
    number = 2,
    pages = {101--128},
    year = 2019
  }
  @techreport{okafor2026counters,
    author = {Okafor, Tomás},
    title = {Accuracy of Automatic Passenger Counters on Crowded Buses},
    institution = {Brightwater Systems},
    number = {BW-TN-2026-006},
    type = {Technical Note},
    year = 2026
  }
cover_page: true
table_of_contents: true
paper: a4
~~~

# Background {#sec:background}

Lakeshore's bus network is built on timed transfers. Outside the peak, most routes run every 20 to 30 minutes and meet at a handful of transfer points, so a rider who misses a connection by a few seconds waits a full headway for the next one. In the authority's 2025 rider survey, missed connections were the most common complaint, ahead of crowding and fares [@lta2025survey, p. 12].

*Transfer protection* is the practice of holding a departing vehicle for a short time when a connecting one is running late. It is long established on railways, and Hadley and Osei [@hadley2019holding] review two decades of evidence that it works for buses when the hold is short and the decision is automatic. Lakeshore's service standards already permit a hold of up to two minutes,[^1] but an operator has no way of knowing whether a late bus is thirty seconds away or five minutes away, and in practice fewer than one late connection in twenty was held.

From September 8 to October 31, 2026, Brightwater and the authority ran a pilot on Routes 4, 11 and 27 in which the bus itself made the decision. This report sets out the rule we tested in @sec:method, what happened in @sec:results, and what we recommend in @sec:recommendations.

# Method {#sec:method}

## The hold rule

Each pilot bus compares its own scheduled departure with the predicted arrival of the buses it connects with. If a connecting bus will arrive late, but by no more than the hold limit, a light on the operator's console asks them to wait, and clears when the other bus has opened its doors. @lst:rule gives the rule as deployed. A bus that is itself more than three minutes late never holds, so that one delay cannot grow into another.

```python
def should_hold(inbound, outbound, limit=90):
    """Hold while the inbound bus can still make its connection."""
    late = inbound.predicted_arrival - outbound.scheduled_departure
    on_time = outbound.delay.total_seconds() < 180
    return on_time and 0 < late.total_seconds() <= limit
```

: The hold rule, from the on-board software. Times are in seconds. {#lst:rule}

## What a hold is worth

A hold trades a short delay for everyone on board against a long one for the riders who would otherwise miss the bus. We valued each hold as the rider-time it saves, net of the rider-time it costs:

$$B = p \, n_t \, H - n_o \, \bar{w}$$ {#eq:benefit}

where $p$ is the probability that the hold saves the connection, $n_t$ the number of riders transferring, $H$ the headway of the held route, $n_o$ the number of riders already on board and $\bar{w}$ the mean length of a hold. A hold is worth making when $B > 0$, that is, when $n_t / n_o > \bar{w} / pH$.

Transfers and loads came from the automatic passenger counters, and arrival and departure times from vehicle location records. The baseline is the same eight weeks of 2025 on the same routes. The trip-level data are published at [data.lakeshoretransit.example/transfer-pilot](https://data.lakeshoretransit.example/transfer-pilot).

# Results {#sec:results}

Missed connections fell at every transfer point, and by more than half across the four (@tbl:results). The mean hold was 37 seconds, well inside the 90-second limit, because most late buses are only slightly late.

| Transfer point | Transfers | Missed, 2025 | Missed, pilot | Mean hold |
| :--- | ---: | ---: | ---: | ---: |
| Harbor Street | 18,420 | 12.8% | 4.9% | 34 s |
| Union Depot | 26,115 | 15.9% | 6.8% | 41 s |
| Mill Road | 9,860 | 13.1% | 5.2% | 29 s |
| College Hill | 7,304 | 14.0% | 6.6% | 38 s |
| **All four** | **61,699** | **14.3%** | **6.0%** | **37 s** |

: Attempted transfers and the share missed, September 8 to October 31. {#tbl:results}

Over the pilot a hold saved the connection 61% of the time. With the observed means of 3.1 transferring riders, 14.6 riders on board and a 24-minute headway, @eq:benefit gives a net saving of about 36 rider-minutes for each hold. The cost shows up where it should: on-time departures on the three routes slipped from 91.4% to 90.6%, and no trip lost more than two minutes to holds over its whole run.

# Discussion {#sec:discussion}

The rule did what the standard always intended, and did it without adding to anyone's workload. Operators told us that the change they valued most was not having to decide:

> The hold light takes the argument out of it. I'm not deciding whether to wait for someone I can see running. The bus has already decided.
>
> — Operator, Route 11, at the debrief of November 4

Three limits on these results should be kept in view:

- The pilot covered one autumn. Winter running times are longer and less predictable, and holds may be both more useful and more costly.

- Counters under-report riders on crowded buses [@okafor2026counters], so $n_o$ is understated at the peak and the benefit there is overstated.

- No pilot route connects with another pilot route, so we have not seen one hold cause the next.

# Recommendations {#sec:recommendations}

1. Make the 90-second rule permanent on Routes 4, 11 and 27.

2. Extend it to the six transfer points listed in @sec:candidates before the spring service change.

3. Keep the limit at 90 seconds. Nothing in @tbl:results argues for a longer one, and the mean hold shows that a shorter one would give up little.

4. Report missed connections each month beside on-time performance, so that the two are read together.

[^1]: *Service Standards*, section 4.3. The standard predates vehicle location data and assumes a radio call to the dispatcher, which takes longer than most holds.

~~~
$kind: appendix
$id: c7v2vm
~~~

# Candidate transfer points {#sec:candidates}

The pilot's four transfer points were chosen because they already had shelter, lighting and room for two buses to stand. @tbl:candidates lists the six further points that meet the same test, in order of the transfers they carry.

| Transfer point | Routes | Transfers per weekday |
| :--- | :--- | ---: |
| Ferry Terminal | 2, 4, 9 | 1,180 |
| Eastgate Mall | 11, 14, 27 | 960 |
| St. Brendan's Hospital | 6, 11 | 815 |
| Canal Street | 4, 14 | 640 |
| Technical College | 9, 27 | 590 |
| Northfield Park and Ride | 2, 6 | 430 |

: Candidate transfer points for the extension. {#tbl:candidates}

In that table, as throughout the report, a *transfer* is a rider who alights from one route and is counted boarding a connecting one at the same stop within 30 minutes. It is *missed* when the connecting bus left after the rider's bus was due but before it arrived.
