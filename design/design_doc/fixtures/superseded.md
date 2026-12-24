~~~
$quill: design_doc@0.1
$kind: main
title: One Radio Channel per Transfer Point
subtitle: Telling a waiting bus that its connection is close
authors:
  - name: Ingrid Halvorsen
    role: Program Manager
organization: Brightwater Systems
status: superseded
superseded_by: BW-DD-2026-004, The Hold Console
issued: 2025-11-03
version: "1.2"
summary: |
  Dispatchers would open one radio channel for each transfer point, and a late operator would call in on it. We accepted this in November 2025 and replaced it four months later, when vehicle location data made the call unnecessary.
context: |
  Today a late operator calls the dispatcher, who calls the waiting bus. Two calls take longer than most holds are worth.
non_goals:
  - Replacing the emergency channel.
rollback: Close the channel. Operators go back to calling the dispatcher.
risks:
  - risk: Two operators talk over each other at a busy transfer point.
    severity: high
    mitigation: The dispatcher may close the channel to all but one bus.
  - risk: Channel numbers are misread at night.
    severity: ""
    mitigation: Accepted. The numbers match the bay signs.
~~~

Each transfer point is given a channel that matches its bay number. The console tunes to it 200 meters before the stop.

## Who may speak

The operator of the late bus speaks first, in one sentence: the route, and how many minutes away it is.

~~~
$kind: alternative
title: Text messages to the console
why_not: The consoles of 2025 had no data connection on Routes 4 and 11.
~~~

~~~
$kind: alternative
title: Leave it to the dispatcher
why_not: Two calls take longer than most holds are worth.
~~~

Nothing changes, and the dispatcher keeps both ends of every call.
