---
area: engine
severity: papercut
quill: resume
title: A text field's example rejects an unquoted year that a document accepts
---
Dates here are `text` in JSON Resume's partial ISO form. In a document, `start_date: 2019` (unquoted, so a YAML integer) reaches the plate as the text `2019` with no warning. The same value in `Quill.yaml` under an array's `example:` is an error: `quill::example_type_mismatch … declares type 'text' but example is integer (2019)`, followed by a second error for the same value, `quill::richtext_example_import … expected a text string`, and the first names the array (`work`) rather than `work[1].start_date`.

I expected the two to agree, either way. I quoted the years in the examples. One rule for both, one diagnostic per fault, and the full path in the first message would have helped.
