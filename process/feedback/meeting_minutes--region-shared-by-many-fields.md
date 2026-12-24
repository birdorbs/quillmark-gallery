---
area: engine
severity: idea
quill: meeting_minutes
title: A value printed once as the heading of a group can be the region of only one of the fields that say it
---
Attendance is an enum on each person, and the page prints it as a group: "Present" and then the names. The word stands for `attendees[0].attendance`, `attendees[1].attendance` and so on, but `qm.region` takes one path. The five fields are reported as reached by no click, and a click on "Present" can lead nowhere useful.

A region that takes several paths, with the editor offering the choice or opening their common parent, would cover this. Any table grouped by an enum has the same shape.
