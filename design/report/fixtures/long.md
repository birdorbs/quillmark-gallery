~~~
$quill: report@0.1
$kind: main
title: Transfer Protection, Route by Route
subtitle: Profiles of the eighteen routes proposed for the network-wide rule
authors:
  - name: Tomás Okafor
    affiliation: Staff Engineer
    email: tomas.okafor@brightwater.example
  - name: Ingrid Halvorsen
    affiliation: Program Manager
organization: Brightwater Systems
prepared_for: Lakeshore Transit Authority
issued: 2027-02-12
number: BW-TR-2027-003
version: "0.9"
status: draft
marking: Client confidential
summary: |-
  This companion to *Holding the Connection* profiles each of the eighteen routes on which the 90-second hold rule could run. For every route it gives the transfer points served, the transfers attempted and missed in autumn 2026, and the holds the rule would have asked for.

  Sixteen routes clear the test set in the pilot report; two do not, and @sec:excluded says why.
references: |
  @techreport{raman2026holding,
    author = {Raman, Priya and Okafor, Tomás and Halvorsen, Ingrid},
    title = {Holding the Connection: Results of the Transfer-Protection Pilot on Routes 4, 11 and 27},
    institution = {Brightwater Systems},
    number = {BW-TR-2026-014},
    year = 2026
  }
cover_page: true
table_of_contents: true
~~~

# How to read the profiles {#sec:how}

Each profile follows the same plan. The opening paragraph places the route and names its timed transfers. The table gives one row per transfer point with the figures defined in the pilot report [@raman2026holding, app. A]. The closing paragraph gives our reading and the recommendation.

A route *clears the test* when the simulated benefit of a hold, in rider-minutes, is positive at every one of its transfer points. Simulated holds apply the deployed rule to the autumn 2026 vehicle location records; nothing in this report was measured on a bus running the rule, except on Routes 4, 11 and 27.

# Route profiles {#sec:profiles}

## Route 2, Harbor Loop {#sec:route-2}

Route 2 runs every 15 minutes outside the peak and meets 3 timed transfers, at Mill Road, Canal Street and Harbor Street. In autumn 2026 its riders attempted 3,561 transfers at those points. @tbl:route-2 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Mill Road | 1,551 | 12.2% | 4.8% | 40 s | 13 |
| Canal Street | 1,251 | 10.9% | 5.5% | 25 s | 14 |
| Harbor Street | 759 | 18.0% | 9.1% | 36 s | 6 |

: Route 2: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-2}

The rule pays for itself at every transfer point on the route, by between 6 and 14 rider-minutes a hold. With a 15-minute headway a missed connection costs a rider far more than a hold costs the bus, and the simulated holds are short. We recommend including Route 2 in the first wave.

## Route 4, Mill Road {#sec:route-4}

Route 4 runs every 30 minutes outside the peak and meets 3 timed transfers, at Ferry Terminal, Canal Street and Mill Road. In autumn 2026 its riders attempted 2,700 transfers at those points. @tbl:route-4 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Ferry Terminal | 489 | 11.6% | 6.5% | 29 s | 25 |
| Canal Street | 665 | 9.5% | 5.1% | 42 s | 5 |
| Mill Road | 1,546 | 16.3% | 7.9% | 38 s | 20 |

: Route 4: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-4}

The rule pays for itself at every transfer point on the route, by between 5 and 25 rider-minutes a hold. With a 30-minute headway a missed connection costs a rider far more than a hold costs the bus, and the simulated holds are short. We recommend including Route 4 in the first wave.

## Route 6, Northfield {#sec:route-6}

Route 6 runs every 30 minutes outside the peak and meets 3 timed transfers, at College Hill, Union Depot and Ferry Terminal. In autumn 2026 its riders attempted 3,482 transfers at those points. @tbl:route-6 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| College Hill | 1,445 | 15.8% | 7.0% | 26 s | 17 |
| Union Depot | 1,052 | 17.8% | 8.4% | 45 s | 24 |
| Ferry Terminal | 985 | 15.5% | 7.9% | 42 s | 12 |

: Route 6: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-6}

The rule pays for itself at every transfer point on the route, by between 12 and 24 rider-minutes a hold. With a 30-minute headway a missed connection costs a rider far more than a hold costs the bus, and the simulated holds are short. We recommend including Route 6 in the first wave.

## Route 9, College Hill {#sec:route-9}

Route 9 runs every 15 minutes outside the peak and meets 2 timed transfers, at Ferry Terminal and St. Brendan's Hospital. In autumn 2026 its riders attempted 1,394 transfers at those points. @tbl:route-9 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Ferry Terminal | 334 | 15.0% | 9.0% | 50 s | 40 |
| St. Brendan's Hospital | 1,060 | 17.9% | 8.2% | 43 s | −3 |

: Route 9: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-9}

The rule does not pay for itself everywhere on this route: at one transfer point or more the riders already on board outnumber those transferring by enough that a hold costs more rider-time than it saves. Route 9 is therefore left out of the first wave; @sec:excluded sets out what would change that.

## Route 11, Union Depot Crosstown {#sec:route-11}

Route 11 runs every 24 minutes outside the peak and meets 3 timed transfers, at Mill Road, College Hill and Canal Street. In autumn 2026 its riders attempted 3,596 transfers at those points. @tbl:route-11 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Mill Road | 1,451 | 10.2% | 4.8% | 32 s | 44 |
| College Hill | 1,584 | 15.6% | 9.3% | 45 s | 50 |
| Canal Street | 561 | 10.3% | 4.4% | 31 s | 39 |

: Route 11: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-11}

The rule pays for itself at every transfer point on the route, by between 39 and 50 rider-minutes a hold. With a 24-minute headway a missed connection costs a rider far more than a hold costs the bus, and the simulated holds are short. We recommend including Route 11 in the first wave.

## Route 14, Canal Street {#sec:route-14}

Route 14 runs every 20 minutes outside the peak and meets 3 timed transfers, at Ferry Terminal, Northfield Park and Ride and Harbor Street. In autumn 2026 its riders attempted 2,771 transfers at those points. @tbl:route-14 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Ferry Terminal | 1,258 | 12.2% | 6.2% | 28 s | 31 |
| Northfield Park and Ride | 317 | 17.5% | 9.7% | 51 s | 33 |
| Harbor Street | 1,196 | 12.4% | 6.0% | 36 s | −2 |

: Route 14: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-14}

The rule does not pay for itself everywhere on this route: at one transfer point or more the riders already on board outnumber those transferring by enough that a hold costs more rider-time than it saves. Route 14 is therefore left out of the first wave; @sec:excluded sets out what would change that.

## Route 17, Eastgate {#sec:route-17}

Route 17 runs every 20 minutes outside the peak and meets 3 timed transfers, at St. Brendan's Hospital, Mill Road and Union Depot. In autumn 2026 its riders attempted 2,065 transfers at those points. @tbl:route-17 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| St. Brendan's Hospital | 311 | 8.5% | 3.5% | 27 s | 35 |
| Mill Road | 363 | 14.6% | 6.0% | 32 s | 35 |
| Union Depot | 1,391 | 9.7% | 4.7% | 38 s | 22 |

: Route 17: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-17}

The rule pays for itself at every transfer point on the route, by between 22 and 35 rider-minutes a hold. With a 20-minute headway a missed connection costs a rider far more than a hold costs the bus, and the simulated holds are short. We recommend including Route 17 in the first wave.

## Route 21, St. Brendan's {#sec:route-21}

Route 21 runs every 24 minutes outside the peak and meets 3 timed transfers, at Union Depot, Eastgate Mall and Ferry Terminal. In autumn 2026 its riders attempted 1,958 transfers at those points. @tbl:route-21 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Union Depot | 598 | 8.7% | 5.1% | 40 s | 39 |
| Eastgate Mall | 248 | 11.5% | 6.0% | 26 s | 20 |
| Ferry Terminal | 1,112 | 12.1% | 5.2% | 41 s | 23 |

: Route 21: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-21}

The rule pays for itself at every transfer point on the route, by between 20 and 39 rider-minutes a hold. With a 24-minute headway a missed connection costs a rider far more than a hold costs the bus, and the simulated holds are short. We recommend including Route 21 in the first wave.

## Route 23, Ferry Terminal {#sec:route-23}

Route 23 runs every 24 minutes outside the peak and meets 3 timed transfers, at Northfield Park and Ride, College Hill and Technical College. In autumn 2026 its riders attempted 3,222 transfers at those points. @tbl:route-23 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Northfield Park and Ride | 763 | 13.7% | 6.3% | 24 s | 43 |
| College Hill | 1,384 | 10.4% | 5.3% | 35 s | 49 |
| Technical College | 1,075 | 9.3% | 3.7% | 39 s | 18 |

: Route 23: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-23}

The rule pays for itself at every transfer point on the route, by between 18 and 49 rider-minutes a hold. With a 24-minute headway a missed connection costs a rider far more than a hold costs the bus, and the simulated holds are short. We recommend including Route 23 in the first wave.

## Route 27, Technical College {#sec:route-27}

Route 27 runs every 15 minutes outside the peak and meets 2 timed transfers, at St. Brendan's Hospital and Eastgate Mall. In autumn 2026 its riders attempted 1,517 transfers at those points. @tbl:route-27 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| St. Brendan's Hospital | 486 | 16.3% | 8.9% | 39 s | 28 |
| Eastgate Mall | 1,031 | 16.5% | 9.8% | 36 s | 41 |

: Route 27: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-27}

The rule pays for itself at every transfer point on the route, by between 28 and 41 rider-minutes a hold. With a 15-minute headway a missed connection costs a rider far more than a hold costs the bus, and the simulated holds are short. We recommend including Route 27 in the first wave.

## Route 31, Airport Flyer {#sec:route-31}

Route 31 runs every 20 minutes outside the peak and meets 2 timed transfers, at Mill Road and Northfield Park and Ride. In autumn 2026 its riders attempted 1,647 transfers at those points. @tbl:route-31 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Mill Road | 252 | 14.4% | 6.9% | 44 s | 39 |
| Northfield Park and Ride | 1,395 | 10.1% | 5.1% | 24 s | 46 |

: Route 31: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-31}

The rule pays for itself at every transfer point on the route, by between 39 and 46 rider-minutes a hold. With a 20-minute headway a missed connection costs a rider far more than a hold costs the bus, and the simulated holds are short. We recommend including Route 31 in the first wave.

## Route 34, Quarry Lane {#sec:route-34}

Route 34 runs every 24 minutes outside the peak and meets 2 timed transfers, at Technical College and Mill Road. In autumn 2026 its riders attempted 1,521 transfers at those points. @tbl:route-34 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Technical College | 673 | 8.8% | 3.8% | 40 s | 34 |
| Mill Road | 848 | 12.7% | 5.2% | 47 s | 29 |

: Route 34: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-34}

The rule pays for itself at every transfer point on the route, by between 29 and 34 rider-minutes a hold. With a 24-minute headway a missed connection costs a rider far more than a hold costs the bus, and the simulated holds are short. We recommend including Route 34 in the first wave.

## Route 38, Lakeshore Drive {#sec:route-38}

Route 38 runs every 30 minutes outside the peak and meets 4 timed transfers, at Technical College, Mill Road, Northfield Park and Ride and Ferry Terminal. In autumn 2026 its riders attempted 4,514 transfers at those points. @tbl:route-38 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Technical College | 227 | 16.3% | 8.4% | 48 s | 16 |
| Mill Road | 1,399 | 15.8% | 7.9% | 34 s | 32 |
| Northfield Park and Ride | 1,411 | 17.3% | 6.8% | 30 s | 42 |
| Ferry Terminal | 1,477 | 14.1% | 7.7% | 26 s | 35 |

: Route 38: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-38}

The rule pays for itself at every transfer point on the route, by between 16 and 42 rider-minutes a hold. With a 30-minute headway a missed connection costs a rider far more than a hold costs the bus, and the simulated holds are short. We recommend including Route 38 in the first wave.

## Route 42, Westbank {#sec:route-42}

Route 42 runs every 30 minutes outside the peak and meets 3 timed transfers, at Ferry Terminal, St. Brendan's Hospital and Technical College. In autumn 2026 its riders attempted 2,786 transfers at those points. @tbl:route-42 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Ferry Terminal | 818 | 17.3% | 10.2% | 32 s | 47 |
| St. Brendan's Hospital | 697 | 9.9% | 4.0% | 38 s | 38 |
| Technical College | 1,271 | 10.6% | 4.7% | 27 s | 16 |

: Route 42: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-42}

The rule pays for itself at every transfer point on the route, by between 16 and 47 rider-minutes a hold. With a 30-minute headway a missed connection costs a rider far more than a hold costs the bus, and the simulated holds are short. We recommend including Route 42 in the first wave.

## Route 45, Old Town Circulator {#sec:route-45}

Route 45 runs every 24 minutes outside the peak and meets 3 timed transfers, at Mill Road, Ferry Terminal and Northfield Park and Ride. In autumn 2026 its riders attempted 2,254 transfers at those points. @tbl:route-45 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Mill Road | 741 | 12.5% | 6.1% | 45 s | 16 |
| Ferry Terminal | 1,288 | 12.5% | 5.9% | 35 s | 40 |
| Northfield Park and Ride | 225 | 14.0% | 6.7% | 24 s | 31 |

: Route 45: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-45}

The rule pays for itself at every transfer point on the route, by between 16 and 40 rider-minutes a hold. With a 24-minute headway a missed connection costs a rider far more than a hold costs the bus, and the simulated holds are short. We recommend including Route 45 in the first wave.

## Route 51, Riverside {#sec:route-51}

Route 51 runs every 20 minutes outside the peak and meets 3 timed transfers, at Technical College, Union Depot and Northfield Park and Ride. In autumn 2026 its riders attempted 2,109 transfers at those points. @tbl:route-51 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Technical College | 441 | 11.2% | 4.4% | 48 s | 41 |
| Union Depot | 1,264 | 12.6% | 6.3% | 40 s | 39 |
| Northfield Park and Ride | 404 | 9.1% | 4.8% | 37 s | 21 |

: Route 51: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-51}

The rule pays for itself at every transfer point on the route, by between 21 and 41 rider-minutes a hold. With a 20-minute headway a missed connection costs a rider far more than a hold costs the bus, and the simulated holds are short. We recommend including Route 51 in the first wave.

## Route 56, Hillcrest {#sec:route-56}

Route 56 runs every 15 minutes outside the peak and meets 2 timed transfers, at Union Depot and Ferry Terminal. In autumn 2026 its riders attempted 1,610 transfers at those points. @tbl:route-56 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Union Depot | 741 | 11.1% | 4.5% | 24 s | 33 |
| Ferry Terminal | 869 | 9.8% | 4.9% | 31 s | 51 |

: Route 56: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-56}

The rule pays for itself at every transfer point on the route, by between 33 and 51 rider-minutes a hold. With a 15-minute headway a missed connection costs a rider far more than a hold costs the bus, and the simulated holds are short. We recommend including Route 56 in the first wave.

## Route 60, Stadium Shuttle {#sec:route-60}

Route 60 runs every 20 minutes outside the peak and meets 3 timed transfers, at Harbor Street, Mill Road and College Hill. In autumn 2026 its riders attempted 2,585 transfers at those points. @tbl:route-60 gives the figures for each.

| Transfer point | Transfers | Missed, 2026 | Missed, simulated | Mean hold | Net benefit |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Harbor Street | 968 | 16.1% | 7.1% | 40 s | 21 |
| Mill Road | 224 | 8.9% | 3.4% | 40 s | 17 |
| College Hill | 1,393 | 17.8% | 7.2% | 50 s | 37 |

: Route 60: transfers, the share missed with and without the rule, and the net benefit of each hold in rider-minutes. {#tbl:route-60}

The rule pays for itself at every transfer point on the route, by between 17 and 37 rider-minutes a hold. With a 20-minute headway a missed connection costs a rider far more than a hold costs the bus, and the simulated holds are short. We recommend including Route 60 in the first wave.

# Routes left out {#sec:excluded}

Two of the eighteen routes fail the test at one transfer point or more: Route 9 (College Hill), Route 14 (Canal Street). In each case the failing point is one where a well-loaded trunk route meets a lightly used feeder, so that a hold delays many riders for the sake of few.

Two changes would bring them in:

1. Hold only in the feeder's favour at those points, never the trunk's. The on-board software supports a one-way rule, but it was not part of the pilot.
2. Shorten the limit to 45 seconds there. On the pilot routes more than half of all holds were shorter than that.

We recommend trying the first on one route for a month before deciding.
