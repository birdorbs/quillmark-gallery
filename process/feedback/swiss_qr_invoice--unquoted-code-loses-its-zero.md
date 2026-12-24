---
area: engine
severity: friction
quill: swiss_qr_invoice
title: A text field typed as 01067 arrives as 1067, with no warning
---
`postal_code: 01067` in a document file, for a field of `type: text`, is read as a number, and the plate gets "1067". `quillmark check` passes. The letter and the QR code then carry a wrong postal code. The editor form is not affected.

Expected: a text field keeps the characters typed, or a diagnostic at the field says that an unquoted number lost its leading 0.

Instead the plate checks the number of digits for ten countries and the help asks for quotes. An invoice number such as 0042 has the same trouble and no such check. A warning from the engine, where a plain scalar's source text differs from the text the field receives, would cover every quill.
