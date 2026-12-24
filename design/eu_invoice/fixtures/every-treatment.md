~~~
$quill: eu_invoice@0.1
$kind: main
number: BD-2026-030
issued: 2026-07-01
supply:
  value: advance_payment
  received: 2026-06-26
items:
  - { description: Framed print, quantity: 2, rate: 240, vat_rate: 25 }
  - { description: Exhibition catalogue, quantity: 10, rate: 14.9, vat_rate: 0 }
  - { description: Packaging machine parts, quantity: 3, rate: 310, vat_treatment: intra_community_supply }
  - { description: Installation abroad, quantity: 1, rate: 900, vat_treatment: reverse_charge }
  - { description: Course for staff, quantity: 1, rate: 650, vat_treatment: exempt }
  - { description: Workshop in Boston, quantity: 1, rate: 1280, vat_treatment: outside_scope }
  - { description: Photographs, detail: Bought from a photographer below the threshold, quantity: 1, rate: 480, vat_treatment: small_business }
currency: EUR
amount_paid: 1000
exemption_reference: Article 132(1)(i) of Directive 2006/112/EC
self_billed: true
cash_accounting: true
language: german
bill_to:
  name: Birdorbs Paper Company B.V.
  address: |
    Papierkade 88
    1011 AB Amsterdam
    Nederland
  tax_id: NL 000000000B00
from:
  name: Birdorbs Design Studio (UK) Ltd
  address: |
    3 Harbourmaster Lane
    Reykjavík
  tax_id: SE 000000000000
payment:
  iban: GB29NWBK60161331926819
tax_representative:
  name: Nordkap Fiskal AB
  address: |
    Fyrgatan 9
    111 00 Stockholm
  tax_id: SE 000000000000
national_vat:
  currency: SEK
  exchange_rate: 11.2345
~~~
