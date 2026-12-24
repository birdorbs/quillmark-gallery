~~~
$quill: meeting_minutes@0.1
$kind: main
title: Release night
held_on: 2026-06-30
starts_at: "22:30"
ends_at: "00:50"
time_zone: CET
link: https://call.birdorbs.example/room/8841?key=2f7c1d90-aa31-4c5e
chair: Marguerite Oyelaran
note_taker: Søren Vestergaard
paper: a4
status: draft
signature_lines: true
marking: Internal use only
items:
  - title: Final checks
    presenter: Søren Vestergaard
    purpose: inform
    discussion: |
      Two checks passed and one did not:

      - The settlement run of June 30 finished at 22:41.
      - The old processor still answers.
      - One of the three engineers on call could not be reached.
    actions:
      - action: Find out why the pager did not ring
  - title: Go or no go
    presenter: Marguerite Oyelaran
    purpose: decide
    discussion: The room was split, and nobody wanted to go ahead with two engineers.
  - { purpose: break }
  - title: What to do instead
    decision: |
      The switch moves to July 7 at the same hour.
      Carried 4 to 1, with one abstention.
    actions:
      - { action: Book the bank's engineer again, owner: søren vestergaard, due: 2026-07-02 }
      - { action: Write to the shops, owner: Søren Vestergaard, due: 2026-07-01 }
      - { action: Put a fourth name on the rota, owner: Platform team }
attendees:
  - { name: Marguerite Oyelaran, attendance: remote }
  - { name: Søren Vestergaard, attendance: remote, role: Payments, email: soren@birdorbs.example }
  - { name: Þórdís Ævarsdóttir, attendance: absent, role: On-call engineer }
  - { name: Ngũgĩ Wanjirũ, role: Finance }
next_meeting:
  held_on: 2026-07-07
~~~
