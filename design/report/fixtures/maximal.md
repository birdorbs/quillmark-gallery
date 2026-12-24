~~~
$quill: report@0.1
$kind: main
title: Moving the Order Ledger from a Nightly Batch to a Continuous Stream, and What It Would Take to Do It Without Losing a Single Order
subtitle: Findings and recommendations of the ledger working group after two quarters of parallel running in the Rotterdam, Gdańsk and Thessaloniki depots, with costs
authors:
  - name: Maximilian von Wolfeschlegelsteinhausenbergerdorff
    role: Principal Engineer, Ledger and Settlement Platform, Tallis & Wren Logistics
    email: maximilian.d'arcy.wolfeschlegelsteinhausenbergerdorff@tallis-wren.example
  - name: Nguyễn Thị Minh Khai
    role: Staff Engineer, Data Infrastructure
    email: minh.khai@tallis-wren.example
  - name: Søren Ødegård
    role: Engineering Manager, Depot Systems
    email: soren.odegard@tallis-wren.example
  - name: Zofia Wiśniewska
    role: Site Reliability Engineer
    email: zofia.wisniewska@tallis-wren.example
  - name: Dimitra Papadopoulou
    role: Depot Operations Lead, Thessaloniki
    email: dimitra.papadopoulou@tallis-wren.example
  - name: Íñigo Etxeberria
    role: Finance Systems Analyst
    email: inigo.etxeberria@tallis-wren.example
  - name: Aoife Ní Bhraonáin
    role: Internal Audit
  - name: Bo Li
    email: bo.li@tallis-wren.example
organization: Tallis & Wren Logistics, Platform Engineering Division, Ledger Working Group
prepared_for: The Architecture Review Board and the Office of the Chief Financial Officer
issued: 2026-10-02
number: TWL-ENG-RPT-2026-0417-LEDGER
version: "3.2-rc1"
status: in_review
marking: Internal use only, not for distribution outside the board
summary: |-
  The order ledger is rebuilt every night from the depots' day files. The batch takes between four and seven hours, fails outright about twice a month, and leaves finance, customer service and the depots working from yesterday's numbers until mid-morning. Since April we have run a streaming ledger beside it in three depots.

  The streaming ledger agreed with the batch to the cent on **99.9987%** of 41.6 million order lines. Every one of the 541 disagreements traced to one of three causes, all of them in the batch. Median freshness went from 19 hours to 4 seconds.

  We recommend:

  1. cutting the three pilot depots over in January, with the batch kept as a nightly check for one quarter;
  2. funding the two engineers and the storage in @tbl:costs; and
  3. retiring the day-file format by the end of 2027.
references: |
  @book{kessler2017streams,
    author = {Kessler, Miriam and Adeyemi, Tunde},
    title = {Streams and Tables: Designing Systems That Never Stop},
    publisher = {Harbourline Press},
    address = {Rotterdam},
    edition = {2},
    year = 2017
  }
  @article{lindqvist2024exactly,
    author = {Lindqvist, M.-A. and Khai, N. T. M. and Li, Bo},
    title = {Exactly Once Is a Property of the Ledger, Not of the Pipe},
    journal = {Journal of Operational Data Systems},
    volume = 9,
    number = 3,
    pages = {214--239},
    year = 2024
  }
  @inproceedings{papadopoulou2025depots,
    author = {Papadopoulou, Dimitra and Ødegård, Søren},
    title = {What a Depot Needs to Know by Six in the Morning},
    booktitle = {Proceedings of the 11th Workshop on Logistics Software},
    pages = {33--41},
    address = {Gdańsk},
    year = 2025
  }
  @techreport{twl2023ledger,
    author = {{Tallis \& Wren Logistics}},
    title = {The Order Ledger: Design and Operating Notes},
    institution = {Tallis \& Wren Logistics},
    number = {TWL-ENG-2023-0088},
    year = 2023
  }
  @misc{audit2026q2,
    author = {{Internal Audit}},
    title = {Second-Quarter Review of Settlement Controls},
    howpublished = {Memorandum to the Audit Committee},
    year = 2026,
    month = jul
  }
  @online{dayfile-spec,
    author = {{Depot Systems}},
    title = {Day-File Format, Revision 14},
    url = {https://docs.tallis-wren.example/depot/day-file/r14},
    year = 2022
  }
  @phdthesis{wisniewska2021clocks,
    author = {Wiśniewska, Zofia},
    title = {Clocks, Watermarks and Late Data in Warehouse Event Streams},
    school = {Baltic Institute of Technology},
    year = 2021
  }
  @article{etxeberria2025close,
    author = {Etxeberria, Íñigo},
    title = {Closing the Books on a Moving Ledger},
    journal = {Finance Systems Quarterly},
    volume = 31,
    number = 1,
    pages = {5--19},
    year = 2025
  }
citation_style: numeric
cover_page: true
table_of_contents: true
numbered_sections: true
paper: us_letter
~~~

# Background and the question we were asked to answer {#sec:background}

Every order that passes through a Tallis & Wren depot is written twice: once by the depot's own system at the moment it happens, and once, hours later, into the **order ledger**, the single record that finance settles against [@twl2023ledger]. The second write is a nightly batch. At 23:30 local time each depot closes its *day file*, a flat export in a format last revised in 2022 [@dayfile-spec], and a job in the central region loads the 38 files in sequence.

That arrangement was sound when the company ran nine depots in one time zone. It has aged badly for three reasons.

- The batch has no slack. It took 2 h 10 min in 2019 and takes between four and seven hours now, so a failure after 03:00 cannot be rerun before the depots open.
- The ledger is *always* stale. Customer service answers "where is my order?" from data that is, on average, nineteen hours old.
- A late correction in one depot forces a reload of every depot behind it in the sequence.
  - The sequence is alphabetical, an accident of the first implementation.
    - Aarhus, which is small and reliable, runs first; Zaragoza, which is neither, runs last.
  - Reordering it has been proposed four times and rejected four times, because settlement reports depend on the order.

The Architecture Review Board asked the working group one question: *can the ledger be fed continuously, with no loss of the guarantees finance relies on, and what would it cost?* This report answers it. @sec:design describes what we built, @sec:results what we measured, @sec:risks what could still go wrong, and @sec:recommendations what we ask the board to approve.

## Terms used in this report

We use *order line* for one item on one order, the unit the ledger counts. An order line is **settled** when its amount can no longer change. *Freshness* is the time between an event in a depot and its appearance in the ledger.[^fresh] We write amounts in euros, and times in UTC unless a depot's local time matters.

[^fresh]: Measured at the 50th and 99th percentiles over a calendar month. The batch's freshness is dominated by the wait for 23:30, which is why its median, 19 h 04 min, is so close to its mean.

### A note on "exactly once"

Much of the debate about streaming ledgers turns on whether a pipe can deliver each message exactly once. We take the position argued by @{lindqvist2024exactly}: it does not matter. What matters is that the ledger can recognise a message it has already applied, and that property belongs to the ledger.[^idem] The design in @sec:design therefore assumes duplicates and reordering as normal conditions, in the manner of @{kessler2017streams} [ch. 7].

[^idem]: In practice, each event carries the depot, the terminal and a sequence number, and the ledger keeps the highest sequence number applied for each terminal. An event at or below that number is dropped. See @lst:apply.

#### Why not fix the batch?

We did try. Parallel loading (2024) cut the run to three hours and doubled the failure rate; incremental day files (2025) never left the Gdańsk test depot. Both are described in @sec:history.

# Design {#sec:design}

## Events, not files

Each depot system already writes a change log for its own recovery. The streaming ledger reads that log directly. A small agent on the depot's database host turns each committed change into an event and publishes it; the ledger service consumes the events, applies them, and records how far it has read. Nothing in the depot's own software changes.

The agent and the service are deliberately dull. @lst:apply is the whole of the logic that decides whether an event is applied; `seen` is a table with one row per terminal.

```rust
/// Applies one event to the ledger, or drops it if it has been applied before.
pub fn apply(tx: &mut Transaction, event: &Event) -> Result<Outcome, LedgerError> {
    let key = (event.depot, event.terminal);
    let last = tx.seen(key)?.unwrap_or(0);

    if event.sequence <= last {
        return Ok(Outcome::Duplicate);
    }
    if event.sequence > last + 1 {
        // A gap: park the event until its predecessors arrive, or the watermark passes.
        tx.park(key, event)?;
        return Ok(Outcome::Parked { missing: last + 1..event.sequence });
    }

    match &event.body {
        Body::LineOpened(line) => tx.insert_line(line)?,
        Body::LineAmended { id, amount } => tx.amend_line(*id, *amount)?,
        Body::LineSettled { id, at } => tx.settle_line(*id, *at)?,
        Body::LineVoided { id, reason } => tx.void_line(*id, reason)?,
    }
    tx.set_seen(key, event.sequence)?;
    tx.unpark_ready(key)?;
    Ok(Outcome::Applied)
}
```

: The apply step of the ledger service. One database transaction covers the write and the bookkeeping, so a crash between them is impossible. {#lst:apply}

A line that is far too long for the measure shows how a listing behaves when a writer pastes one in:

```sh
ledgerctl replay --depot RTM --from 2026-04-01T00:00:00Z --to 2026-04-02T00:00:00Z --verify-against batch --report /var/tmp/replay-RTM-2026-04-01.json --fail-on-mismatch
```

## Late data and the watermark

Depot terminals go offline: a handheld scanner in a cold store may hold its events for an hour. The ledger must decide when a period is complete. We use a *watermark* per depot, in the sense of @{wisniewska2021clocks}: the time before which no further event is expected. If $t_i$ is the event time last seen from terminal $i$ and $\delta_i$ its allowed lateness, the depot's watermark is

$$W = \min_{i \in T} \left( t_i - \delta_i \right)$$ {#eq:watermark}

and a period $[a, b)$ is closed when $W \ge b$. The expected staleness of a closed period under a lateness distribution with density $f$ is then

$$\mathbb{E}[S] = \int_0^{\delta_{\max}} s \, f(s) \, ds + \delta_{\max} \Pr(s > \delta_{\max}) \approx \frac{1}{\lambda}\left(1 - e^{-\lambda \delta_{\max}}\right)$$ {#eq:staleness}

for exponentially distributed lateness with rate $\lambda$. With the measured $\lambda = 0.31\ \text{min}^{-1}$ and $\delta_{\max} = 45$ minutes, @eq:staleness gives 3.2 minutes, against 3.4 observed. The cases are:

$$\text{outcome}(e) = \begin{cases} \text{applied} & \text{if } t_e \ge W \\ \text{applied, period reopened} & \text{if } W - 24\,\text{h} \le t_e < W \\ \text{rejected to audit} & \text{otherwise} \end{cases}$$

## What finance sees

Nothing changes in the settlement reports; that was a condition of the pilot. What changes is when they can be run. @fig:freshness shows the share of order lines visible in the ledger by time since the event.

![Bar chart of the share of order lines visible within one minute, 1, 6, 12, 19 and 30 hours of the event, for the batch and the stream](images/freshness.png)

: Share of order lines visible in the ledger, by time since the event. The grey bars are the batch and the blue the stream. {#fig:freshness}

Period close moves from "the morning after" to "45 minutes after midnight, local", as @{etxeberria2025close} proposed, and the month-end close loses the day it used to spend waiting for the last batch.

# Results {#sec:results}

## Agreement with the batch

For 26 weeks both ledgers ran side by side in three depots. Each morning a reconciliation job compared them line by line. @tbl:agreement gives the totals.

| Depot | Order lines | Disagreements | Agreement | Median freshness | 99th percentile |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Rotterdam | 22,418,907 | 212 | 99.9991% | 3.1 s | 41 s |
| Gdańsk | 11,052,336 | 187 | 99.9983% | 4.4 s | 2 min 08 s |
| Thessaloniki | 8,130,771 | 142 | 99.9983% | 5.0 s | 6 min 50 s |
| **All three** | **41,602,014** | **541** | **99.9987%** | **4.0 s** | **1 min 37 s** |

: Reconciliation of the streaming ledger against the batch, April 1 to September 30, 2026. {#tbl:agreement}

The three depots differ most in what arrives late. @tbl:lateness breaks their lateness down by month and by the kind of event.

| Depot | Month | Shipped | Received | Returned | Adjusted | Reopened | Rejected | Median lateness |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Rotterdam | July | 3,204,118 | 498,210 | 41,007 | 2,218 | 31 | 0 | 2.9 s |
| Rotterdam | August | 2,981,440 | 471,902 | 39,655 | 2,094 | 27 | 1 | 3.0 s |
| Gdańsk | July | 1,588,031 | 240,116 | 18,440 | 1,307 | 44 | 0 | 4.2 s |
| Gdańsk | August | 1,502,776 | 233,981 | 17,902 | 1,288 | 39 | 0 | 4.6 s |
| Thessaloniki | July | 1,160,502 | 171,300 | 12,918 | 1,016 | 58 | 2 | 4.9 s |
| Thessaloniki | August | 1,098,447 | 165,227 | 12,300 | 987 | 61 | 0 | 5.3 s |

: Events by depot, month and kind, with those that reopened a period or were rejected. {#tbl:lateness}

Over the three depots the share of events that reopen a period is

$$r = \frac{n_{\text{reopened, Rotterdam}} + n_{\text{reopened, Gdańsk}} + n_{\text{reopened, Thessaloniki}}}{n_{\text{shipped}} + n_{\text{received}} + n_{\text{returned}} + n_{\text{adjusted}}} \approx 1.9 \times 10^{-5}$$ {#eq:reopened}

for the two months together.

All 541 disagreements were investigated by hand. They fall into three groups, and in each the stream was right:

1. **Midnight straddlers (388).** An order amended between 23:30 and midnight local time lands in two day files, and the batch applies the amendments in file order, not event order.
2. **Voided-then-restored lines (131).** The day file has no record type for a restored line, so the batch leaves it void.
   1. Internal Audit had flagged this class in July [@audit2026q2].
   2. The stream handles it as an ordinary amendment.
3. **Currency rounding (22).** The batch rounds each line and then sums; the depot rounds the sum. ~~We first took this for a stream bug.~~ The stream follows the depot.

## Cost

| Item | One-off | Per year | Note |
| :--- | ---: | ---: | :--- |
| Ledger service, two regions | €0 | €186,000 | Replaces the batch cluster (€141,000) |
| Depot agents, 38 hosts | €19,000 | €7,600 | Runs on existing database hosts |
| Event storage, 13 months | €0 | €64,500 | 2.1 TB per month, compressed |
| Two engineers, 12 months | €310,000 | €0 | Cutover and day-file retirement |
| Parallel running, one quarter | €35,250 | €0 | Batch kept as a check |
| **Total** | **€364,250** | **€258,100** | Net of the batch: **€117,100** a year |

: What the change costs. Figures are the finance office's, at 2026 prices. {#tbl:costs}

The complete depot schedule follows. It runs past one page on purpose.

| Depot | Code | Time zone | Day files per month | Mean batch duration | Cutover wave |
| :--- | :--- | :--- | ---: | ---: | :--- |
| Aarhus | AAR | CET | 30 | 4 min | 2 |
| Antwerp | ANR | CET | 30 | 11 min | 2 |
| Athens | ATH | EET | 30 | 9 min | 3 |
| Barcelona | BCN | CET | 30 | 14 min | 3 |
| Bari | BRI | CET | 30 | 5 min | 3 |
| Bilbao | BIO | CET | 30 | 6 min | 3 |
| Bremen | BRE | CET | 30 | 8 min | 2 |
| Brno | BRQ | CET | 30 | 5 min | 2 |
| Bucharest | OTP | EET | 30 | 10 min | 3 |
| Cork | ORK | GMT | 30 | 4 min | 4 |
| Dublin | DUB | GMT | 30 | 9 min | 4 |
| Gdańsk | GDN | CET | 30 | 12 min | 1 |
| Genoa | GOA | CET | 30 | 7 min | 3 |
| Gothenburg | GOT | CET | 30 | 8 min | 2 |
| Hamburg | HAM | CET | 30 | 16 min | 2 |
| Helsinki | HEL | EET | 30 | 7 min | 2 |
| Klaipėda | KLJ | EET | 30 | 4 min | 2 |
| Le Havre | LEH | CET | 30 | 9 min | 4 |
| Lisbon | LIS | WET | 30 | 8 min | 4 |
| Liverpool | LPL | GMT | 30 | 10 min | 4 |
| Lyon | LYS | CET | 30 | 9 min | 4 |
| Malmö | MMX | CET | 30 | 5 min | 2 |
| Marseille | MRS | CET | 30 | 11 min | 4 |
| Milan | MXP | CET | 30 | 13 min | 3 |
| Munich | MUC | CET | 30 | 10 min | 2 |
| Oslo | OSL | CET | 30 | 6 min | 2 |
| Piraeus | PIR | EET | 30 | 12 min | 3 |
| Porto | OPO | WET | 30 | 6 min | 4 |
| Poznań | POZ | CET | 30 | 7 min | 2 |
| Riga | RIX | EET | 30 | 5 min | 2 |
| Rotterdam | RTM | CET | 30 | 21 min | 1 |
| Southampton | SOU | GMT | 30 | 9 min | 4 |
| Tallinn | TLL | EET | 30 | 4 min | 2 |
| Thessaloniki | SKG | EET | 30 | 10 min | 1 |
| Trieste | TRS | CET | 30 | 6 min | 3 |
| Valencia | VLC | CET | 30 | 9 min | 3 |
| Vienna | VIE | CET | 30 | 8 min | 2 |
| Zaragoza | ZAZ | CET | 30 | 17 min | 3 |

: Every depot, in batch order, with its place in the proposed cutover. {#tbl:depots}

# Risks {#sec:risks}

> A ledger that is right at six in the morning is worth more to a depot than one that is right at midnight and wrong until nine.
>
> — @{papadopoulou2025depots}

The pilot retired the risks we most feared, and found two we had not listed.

<table widths="2 1 1 4" aligns="left center center left">
<thead>
<tr><th rowspan="2" valign="bottom">Risk</th><th colspan="2">Assessment</th><th rowspan="2" valign="bottom">What we will do</th></tr>
<tr><th>Likelihood</th><th>Impact</th></tr>
</thead>
<tbody>
<tr><td>A depot agent falls behind unnoticed</td><td>Medium</td><td>High</td><td>Alert on watermark age over 10 minutes; page at 30</td></tr>
<tr><td>Change-log format differs in the four oldest depots</td><td>High</td><td>Medium</td><td>Upgrade those depots first, in wave 4<br>Budgeted in @tbl:costs</td></tr>
<tr><td>Month-end close run before every watermark has passed</td><td>Low</td><td>High</td><td>The close job refuses to start; finance can override with two signatures</td></tr>
<tr><td>Event storage grows faster than forecast</td><td>Medium</td><td>Low</td><td>Review at 6 months; tiered storage is already priced</td></tr>
</tbody>
</table>

: Open risks after the pilot. {#tbl:risks}

Before cutover, each depot's checklist must read as follows:

- [x] Agent installed and publishing for 14 days
- [x] Reconciliation clean for 7 consecutive days
- [ ] Depot lead has signed the runbook
- [ ] Finance has run a trial period close

Water of crystallisation does not come into it, but the notation is available: H<sub>2</sub>O, 10<sup>−6</sup>, and <u>underlined</u> text. Inline code such as `ledgerctl status --depot RTM` sits in the line without disturbing its leading, and a long address breaks where it can: [https://docs.tallis-wren.example/ledger/streaming/runbooks/cutover-and-rollback#when-the-watermark-stalls](https://docs.tallis-wren.example/ledger/streaming/runbooks/cutover-and-rollback#when-the-watermark-stalls).

# Recommendations {#sec:recommendations}

1. Cut Rotterdam, Gdańsk and Thessaloniki over to the streaming ledger on January 12, 2027.
2. Keep the batch running nightly as an independent check until April 30, 2027, and retire it depot by depot in the waves of @tbl:depots.
3. Approve the costs in @tbl:costs.
4. Withdraw the day-file format [@dayfile-spec] on December 31, 2027, and tell integrators now.
5. Ask Internal Audit to review the reconciliation evidence in @sec:evidence before the January cutover [@audit2026q2; @twl2023ledger, sec. 6].

~~~
$kind: appendix
~~~

# Reconciliation evidence {#sec:evidence}

The reconciliation job writes one record per disagreement. The schema is fixed, and the full set of 541 records is held with Internal Audit.

```json
{
  "depot": "GDN",
  "line": "GDN-2026-07-14-0048812-03",
  "batch": { "amount": "118.40", "status": "void" },
  "stream": { "amount": "118.40", "status": "open" },
  "class": "voided_then_restored",
  "resolved_in_favour_of": "stream",
  "reviewed_by": "a.nibhraonain"
}
```

: One reconciliation record. {#lst:record}

## Sampling

Beyond the line-by-line comparison, Audit drew a random sample of 2,000 agreeing lines and checked each against the depot's paper trail. None was wrong in both ledgers.

### How the sample was drawn

Uniformly over order lines, stratified by depot in proportion to volume.

~~~
$kind: appendix
~~~

# Earlier attempts {#sec:history}

## Parallel loading, 2024

Loading the day files in parallel cut the batch to about three hours. It also made the load order nondeterministic, and settlement reports for straddling orders began to differ from run to run. It was withdrawn after six weeks.

## Incremental day files, 2025

An hourly day file was trialled in Gdańsk. The format has no way to say "this replaces what I told you an hour ago", so every amendment needed a manual correction.

~~~
$kind: appendix
~~~

# Glossary

**Day file.** The nightly flat export a depot produces for the batch.

**Order line.** One item on one order.

**Watermark.** The time before which a depot expects no further events; see @eq:watermark.
