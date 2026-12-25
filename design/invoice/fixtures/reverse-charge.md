~~~
$quill: invoice@0.1
$kind: main
number: BD-2026-015
issued: 2026-02-20
terms: due_on_receipt
reference: PO BP-2304
items:
  - { description: Brand workshop, detail: "Two days in Amsterdam, per day", quantity: 2, rate: 1450 }
  - { description: Campaign concept, quantity: 1, rate: 3800 }
currency: EUR
tax_label: VAT
paper: a4
payment_details: IBAN DE47 0000 0000 0005 5501 42
bill_to:
  name: Birdorbs Paper Company B.V.
  attention: Pieter de Graaf
  address: |
    Papierkade 88
    1011 AB Amsterdam
    Netherlands
  tax_id: VAT NL 000000000B00
from:
  name: Birdorbs Design Studio GmbH
  address: |
    Hafenweg 3
    20457 Hamburg
    Germany
  email: accounts@design.birdorbs.example
  tax_id: VAT DE 000 000 000
tax_details:
  supplied: 2026-02-18
  note: Reverse charge. The customer accounts for the VAT.
~~~
