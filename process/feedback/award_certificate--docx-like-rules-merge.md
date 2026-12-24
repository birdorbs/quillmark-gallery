---
area: docx
severity: friction
quill: award_certificate
title: Two write-on rules one under the other become one in Word
---
Two consecutive `block(width: 80%, height: 20pt, stroke: (bottom: 0.5pt), sym.space.nobreak)` for a sentence written by hand export as two paragraphs with the same `w:pBdr`. A word processor joins the borders of adjacent paragraphs that match, so only the last rule shows, and a name's rule above them vanished as well. No warning.

Setting the first rule as a one-cell grid with a bottom stroke keeps both. The exporter could write a `w:between` border, or a table, where like bordered blocks meet.
