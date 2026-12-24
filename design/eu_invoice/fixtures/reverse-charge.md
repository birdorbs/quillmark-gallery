~~~
$quill: eu_invoice@0.1
$kind: main
number: BD-2026-015
issued: 2026-02-20
supply:
  value: completed
  until: 2026-02-18
terms: due_on_receipt
reference: PO BP-2304
items:
  - { description: Brand workshop, detail: "Two days in Amsterdam, per day", quantity: 2, rate: 1450, vat_treatment: reverse_charge }
  - { description: Campaign concept, quantity: 1, rate: 3800, vat_treatment: reverse_charge }
language: english
bill_to:
  name: Birdorbs Paper Company B.V.
  attention: Pieter de Graaf
  address: |
    Papierkade 88
    1011 AB Amsterdam
    Netherlands
  tax_id: NL 000000000B00
from:
  name: Birdorbs Design Studio GmbH
  address: |
    Hafenweg 3
    20457 Hamburg
    Germany
  email: accounts@design.birdorbs.example
  tax_id: DE 000 000 000
payment:
  iban: DE47 0000 0000 0005 5501 42
~~~
