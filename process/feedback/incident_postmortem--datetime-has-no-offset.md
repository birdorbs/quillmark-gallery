---
area: engine
severity: idea
quill: incident_postmortem
title: A `datetime` holds no UTC offset, so elapsed time is wrong across a clock change and a log's own timestamps are refused
---
The quill computes time to detect, mitigate and resolve from four `datetime` fields. The type takes `YYYY-MM-DDThh:mm[:ss]` "with no offset". Logs, alerting tools and chat exports write `2026-10-06T13:41:09Z` or `-07:00`, so an agent must convert every value, and an incident that runs through a daylight-saving change gives a duration an hour off with no way for the plate to know.

I added a `time_zone` text field and told the writer to use UTC where the clocks changed. An optional offset on the value, or a `datetime` that accepts one and hands the plate UTC beside the wall-clock time, would remove the instruction and the error.
