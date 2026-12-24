---
area: engine
severity: idea
quill: status_report
title: A plate cannot say which part to shorten when a one-page document runs to two
---
A status report is worth most on one page. The plate can test `here().page() > 1` at the end and `qm.warn` one field, but the overflow belongs to no field: any of seven arrays could give way. I print no warning, because a warning at an arbitrary field misleads. A `qm.warn(none, ..)` that shows at the document rather than at a field would fit.
