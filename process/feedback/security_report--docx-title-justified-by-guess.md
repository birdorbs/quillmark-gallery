---
area: docx
severity: friction
quill: security_report
title: A ragged two-line title is written as justified in Word when its first line is nearly full
---
The report kit sets every heading with `par(justify: false)`, and the PDF shows it ragged. In the Word file the title "Birchwood Veterinary Booking Site" carries `<w:jc w:val="both"/>`, and LibreOffice opens a wide gap in its first line. "Moving the Parish Library to One Catalogue", through the same plate, carries no `w:jc`. The same title does it in design_doc, incident_postmortem and report too.

Smallest case: `quillmark render quills/report/0.1.0 doc.md -o doc.docx`, where `doc.md` holds only `title: Birchwood Veterinary Booking Site`.

Expected: the alignment the plate set. It looks as though the exporter infers it from how full the lines are; that is a guess from two titles, not from its source. Nothing was done in the quill, since the plate already says what it means. Reading `par.justify` where it is known would help.
