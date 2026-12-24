Role: fixer (/home/user/briefs/FIXER.md) for `swiss_qr_invoice`, review /home/user/reviews/swiss_qr_invoice/round-1.md.

The billing, money and other kits are frozen: additive changes only, and every member's `npm run references -- <member>` must still say `same`. Another fixer is working on `resignation_letter` and `press_release`: leave those alone.
Carry over what was learned on `eu_invoice` (read its plate and brief):
- French: "Acompte reçu le" over a date, "Prix unitaire HT", "Montant HT". German: "Anzahlung erhalten am". Keep the MWST/TVA/IVA wording Swiss.
- Label the VAT sum row through `taxed-totals(headings: (sum: ..))`, and extend the rounding note to a discount spread over several rates.
- Check details that go missing silently, impossible dates, and an advance payment without a date.
Verify every payload rule against the six-group.com implementation guidelines (host is reachable), decode the QR from a rendered page and compare it byte for byte with the expected payload for the example and every fixture that has one, and measure the payment part's dimensions in the PDF.
