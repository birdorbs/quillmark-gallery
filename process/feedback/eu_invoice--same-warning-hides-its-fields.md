---
area: cli
severity: papercut
quill: eu_invoice
title: A plate warning raised at two fields names only the first
---
The plate calls `qm.warn` with the same words at `tax_representative.address` and `tax_representative.tax_id`. `quillmark render` prints the warning once, `at main.tax_representative.address`, then "2 times; --json lists each". The second field is named nowhere, so the person fixes the first and meets the warning again.

Expected: every path under the one message, or at least the first few. The words here had to serve both fields; a plate can give each field its own sentence, and would do so if it knew that equal ones are folded.
