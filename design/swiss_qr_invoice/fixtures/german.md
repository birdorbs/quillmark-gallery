~~~
$quill: swiss_qr_invoice@0.1
$kind: main
number: BD-2026-017
issued: 2026-03-02
supply: on_invoice_date
terms:
  value: other
  days: 20
reference: PO BP-2304
items:
  - { description: Verpackungsgestaltung, detail: "Sechs Röstungen, je Beutel", quantity: 6, rate: 450, vat_rate: 8.1 }
  - { description: Artdirection, detail: "Zwei Fototage, pro Stunde", quantity: 14.5, rate: 160, vat_rate: 8.1 }
  - { description: Menütafeln, detail: "Eiche, je Tafel", quantity: 9, rate: 184.35, vat_rate: 8.1 }
  - { description: Gedrucktes Handbuch, detail: "48 Seiten, fadengeheftet, je Exemplar", quantity: 25, rate: 18.4, vat_rate: 2.6 }
  - { description: Übernachtung am Aufnahmeort, detail: "Pro Nacht, mit Frühstück", quantity: 2, rate: 145, vat_rate: 3.8 }
  - { description: Rabatt für Stammkundschaft, quantity: 1, rate: -200, vat_rate: 8.1 }
discount_rate: 5
amount_paid: 2000
language: german
bill_to:
  name: Birdorbs Paper Company AG
  attention: Kerning Malone, Einkauf
  street: Papiergasse
  building_number: "88"
  postal_code: "8001"
  town: Zürich
from:
  name: Birdorbs Design Studio Sàrl
  street: Quai des Oiseaux
  building_number: "14"
  postal_code: "1201"
  town: Genève
  email: accounts@design.birdorbs.example
  phone: +41 22 555 01 42
  tax_id: CHE-000.000.000 MWST
payment:
  iban: CH4900000000055501420
  message: Auftrag BP-2304 vom 2. Februar
  perforated: true
~~~

Vielen Dank für die Zusammenarbeit. Die Menütafeln liefern wir am 9. März direkt ins Café.
