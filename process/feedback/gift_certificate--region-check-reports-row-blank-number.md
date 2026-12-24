---
area: cli
severity: papercut
quill: gift_certificate
title: An unanswered number in a table row is listed as a filled field no click reaches
---
`vouchers` has rows of `value: { type: number }`. In the example the second row has no `value`. `npm run check` reports `no click reaches main.vouchers[1].value`, though nobody filled it and a zero prints nothing. Text fields left out of a row are not listed.

I made the field `number?`, after which the note went. Leaving a value that is only the type's blank off the list would match "every filled field".
