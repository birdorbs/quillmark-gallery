---
area: engine
severity: idea
quill: eu_invoice
title: A rule that joins two fields can live only in the plate, where a model reading the schema never sees it
---
A reverse charge needs `bill_to.tax_id`; a taxable row needs `vat_rate`; a Swiss IBAN needs `payment.bic`. The plate says each with `qm.warn`, which works well in the editor. Someone filling the document from the JSON Schema alone learns it only from prose in descriptions, or after a render. A declarative "warn when X is blank while Y is Z" in Quill.yaml, exported as `if`/`then`, would say it up front.
