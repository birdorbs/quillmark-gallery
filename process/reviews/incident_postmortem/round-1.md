# incident_postmortem, round 1

**Verdict.** This is the stronger design of the two: the rail and the four bars are a real idea, the arithmetic across midnight, month ends, leap day and year end is correct, and out-of-order times are refused with a clear warning. A document written from the schema alone came out right first time, apart from one YAML quoting slip of my own. But the page does not print the number every reader asks for, how long users were affected. It never says that an unresolved incident is unresolved. And with times in seconds it puts "Started" and "Detected" on the wrong events. The first page is close to what a busy engineer needs; those gaps are what stand between it and excellent.

## Must fix

1. **The length of the outage is missing, and the heaviest bar suggests a wrong one.** (`plate.typ:104-109`) The page prints detect, mitigate (from detection), resolve and a black "Total duration, 3 h 21 min". Users were affected for 1 h 8 min, started to mitigated. That figure is nowhere on the first page except where the example's writer worked it out by hand ("For 68 minutes…"), and the `summary` description tells writers to leave durations out because the page has them. A manager will quote 3 h 21 min, three times too long. Add a row such as "Users affected", started to mitigated, first and in the strongest weight, and let total duration step back. Cutting "Time to resolve" or "Total duration" keeps the block at four rows; they differ only by the detection time.

2. **An open incident looks closed.** A blank `resolved` means "still open" by the schema, yet the page says nothing. In `undetected`, "Happened Nov 28 to Dec 3" ends on the *mitigation*, and a reader takes it as over. With only `started` and `detected` (`h-detectonly_ongoing.png`) there is one bar, "Time to detect", and the rail turns to a hairline, the brief's sign for "after the incident", at an event reading "Still down". Where `started` is known and `resolved` is not, print "Not resolved" (or "Ongoing" with no mitigation) in Happened, print no end date taken from another moment, and keep the rail live to the last entry (`:76-82`, `:177`).

3. **Turning points go to the wrong event when times have seconds.** The schema's pattern accepts `:ss` and logs have them, but matching is by minute and takes the first row of that minute (`:143`, `:164-165`). In `h-seconds.png`: started 10:00:40 labels an event at 10:00:10, "Before the start, same minute"; detected 10:01:20 labels the event at 10:01:05, with "+25 s" beside it while the page's Time to detect says 40 s. The true events stand below as ordinary stops. Prefer an exact match, and fall back to the minute only when none exists.

## Should fix

1. **The first page gives clock times with no time zone.** "06:41–07:08" stands alone; the zone appears only under the Timeline heading, and with no timeline (`minimal`) it is printed nowhere. Put it once by the durations or under Happened: "Oct 6, 2026 / times in PDT".

2. **Two events in one minute split a turning point badly.** With detected at 10:00 and two rows there, "The deploy starts" gets STARTED · DETECTED and "The alert fires" is an ordinary stop. "The rollback finishes" gets MITIGATED · RESOLVED and "The incident is closed" falls outside the violet rail as though it came after (`h-equal.png`). When a minute has several rows and several marks, hand the marks out in order, the last to the last row, and count rows in the closing minute as inside. State the rule in the `timeline` description, since the writer controls the order.

3. **A long timeline loses its date.** In 40 events, and on page 4 of `maximal`, a page opens at "02:25" or "19:31" with no day above it, while every other table in the kit repeats its heading. Repeat the day label on the new page, e.g. as a grid header. An additive option in the kit's `timeline`.

4. **The last event can stand alone.** At 40 events page 3 opens with one stop, RESOLVED, cut from its rail (`h-forty-3.png`). Keep the last two entries together.

5. **The Action column is starved.** The text that matters gets about 35% of the width, so ordinary one-line actions take three lines, and five in `maximal`. `Owner` at `0.6fr` takes space it does not use (`:205`). Give Action at least half: `auto` for Owner with a cap, or set `type` in small type under the action.

6. **Due dates have no year.** "Jan 15" in a report of December 2026 is next year; the sibling design document prints the year. Print it where the actions' years differ from the issue date's. The bars have the same gap: 23:50 on Feb 28, 2028 to Jan 1, 2029 prints as "Feb 28, 23:50 – Jan 1, 00:00" (`h-leap.png`).

7. **Wide log lines wrap without a mark, and unbroken ones leave the paper.** The body asks for log lines between fences; a log line is routinely over the 70 characters that fit. It wraps to column 0, so one entry looks like three (`host-2.png`), and a run with no space runs off the page with no warning (shown in `design_doc`, same kit). Wants a shrink, hanging indent and warning in the kit behind a parameter; meanwhile state the 70 characters in the body description.

8. **On a long record, page 1 holds no facts of the incident's length.** `maximal`: six title lines and eight authors with addresses push all four durations and the summary to page 2. Put severity, times and summary ahead of the authors, or put authors on fewer lines, past three.

## Polish

1. **Durations drop their remainder.** 1 min 50 s prints "1 min", and "+1 d" stands for 1 d 15 min; the total says "307 d 10 min" where the rail says "+307 d" for the same moment. Under ten minutes print seconds where any time has them, and round instead of cutting.
2. **The rail breaks at each day.** The line runs on under the last event, stops in white space, and restarts under the label, so the violet length the brief wants as "visible" is cut at midnight. Either end it at the stop, or carry it through past the label. A small nub also pokes out above the first stop after a break (`naive-2.png` 00:06, `maximal` 02:25).
3. **A row with a time and no event** prints a bare stop; a warning at `event` would help.
4. **An action with neither owner nor date** looks finished. Print "Unassigned" in the muted colour, and warn when `status` is `final`.
5. **An action row with no `action` text** still counts in "1 of 3 done". Leave it out or warn.
6. **Equations draw in Noto Sans Math** amid a serif (`maximal` p. 4). Say in the brief that this is accepted, or carry the sibling's math face.
7. **"Severity: Sev 2 / Major" in the form reads "Sev2".** Give the enum titles if the engine allows them.
8. **Say "no offset, no Z" in the time descriptions.** A model copying from logs types `…T10:00Z`; the engine refuses the whole document. Its message is clear, but the description could prevent it.
9. **Bars in Word** sit above their line and pass the margin, as the brief admits. A shaded table cell might hold better.

## Time arithmetic, checked by hand

| Case | Result |
| --- | --- |
| Example: 27 min, 41 min, 2 h 54 min, 3 h 21 min; −31 d 20 h, −30 d 4 h | Right |
| Nov 30, 22:47 to Dec 1, 03:40 = 4 h 53 min | Right |
| Feb 28 to Mar 1, 2028 (leap), to Jan 1, 2029 = 307 d 10 min | Right |
| Dec 31 to Jan 1 | Right |
| Detected before started; resolved before mitigated | Warned at the field, durations withheld, no live rail. Good |
| Four equal times | "0 s" and slivers of bar. Honest, if odd |
| No start; no moments; no times at all | Sound |
| Rows typed out of order; untimed rows | Sorted, untimed row stays under its neighbour. Good |
| Seconds | Wrong labels, Must fix 3 |
| `Z`, an offset, a space for the T, a date alone | Refused with a clear hint |

## The timeline at three sizes

- **3 events**: excellent. Compact, and the merged "Mitigated · Resolved" reads well.
- **15 events**: the size it is made for. Turning points are found at a glance and the elapsed column is useful.
- **40 events**: holds together over three pages with nothing split or overlapping, and the filled stops still stand out. It loses the date on each new page and strands the last event (Should fix 3 and 4).

## What holds

Blameless wording is asked for in the right places and the example keeps to it. Example facts agree across log, timeline and prose (13:00Z is 06:00 PDT; 68 minutes; 27 minutes). Blank and minimal pages are sound. `check` passes with the one documented note. Provenance is complete. The plate builds on kit parts, reads in page order and has no dead code.

## Renders looked at

At 110 ppi, every page: example (4), blank, `minimal`, `maximal` (6), `a4` (4), `undetected`, my schema-only document `naive` (4), `host` (2), and fifteen time and length cases `h-*` (18 pages). At 200 ppi: example, 4 pages. Word through LibreOffice (4). Form, full length. All in `/home/user/scratch/incident_postmortem/critic/`.
