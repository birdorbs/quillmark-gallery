~~~
$quill: status_report@0.1
$kind: main
title: Payments team
health: on_track
summary: Card payments moved to the new processor on April 22 with no interruption, and refunds follow in May.
period_start: 2026-04-01
period_end: 2026-04-30
issued: 2026-05-04
highlights:
  - Moved card payments to the new processor, 41,200 transactions in the first week
  - Closed the last two findings of the March security review
  - Cut the nightly settlement run from three hours to twenty minutes
next_steps: []
metrics:
  - { name: Payments per day, current: 5886 }
  - { name: Failed payments, previous: 1.25, current: 0.9, unit: percent, better_when: lower }
  - { name: Cost per payment, previous: 0.31, current: 0.27, unit: $, better_when: lower }
  - { name: Mean settlement time, previous: 180, current: 20, unit: min, better_when: lower }
  - { name: Spent on the move so far, previous: 1.2, current: 1.4, unit: $M, better_when: lower }
  - { name: Old processor's monthly fee, previous: 1350, current: 1200, unit: US$, better_when: lower }
  - { name: Refunds waiting, previous: 14, current: 14, better_when: lower }
authors:
  - { name: Marguerite Oyelaran, role: Team lead }
  - { name: Søren Vestergaard, role: Payments engineer }
organization: First Birdorbs Savings & Loan
budget:
  - item: Licences
    budget: 250000.5
    spent: 120000
  - item: Contract engineers
    budget: 90000
~~~

# How we will retire the old processor

The contract runs to September 30. Until then the old processor stays connected and takes any payment the new one refuses, which so far is about one in four thousand.

1. Refunds move in May.
2. Standing payments move in June, after the quarter closes.
3. The old connection is switched off in August.
