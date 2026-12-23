---
area: engine
severity: idea
quill: resume
title: There is no year-month or year-only date type
---
A resume dates jobs by month and degrees by year. `date` needs a day, so a resume's dates cannot be `date` without asking the writer for a day nobody prints, and JSON Resume data (`2023-06`, `2023`) would not load. I typed them `text` and parse the ISO prefix in the kit, which gives up the editor's date control, validation, and `qm.ink`'s display patterns.

A `date` with `precision: month | year` (stored as `YYYY-MM` or `YYYY`, arriving as a `datetime` at the first of the period, with a month picker in the editor) would cover resumes, invoices by period, publication dates and expiry months.
