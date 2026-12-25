~~~
$quill: invoice@0.1
$kind: main
number: INV-2026-REVISED-0000014
issued: 2026-05-20
terms: net_60
reference: PO 4500018273645/0010-BP-2291-B
items:
  - { description: "Showroom signage", detail: "Fascia, projecting sign and window graphics", quantity: 1, rate: 2450000, tax_rate: 25 }
  - { description: "Printed brand guide", detail: "Per copy", quantity: 1200, rate: 184.5, tax_rate: 6 }
  - { description: "Training day", detail: "Freed from tax as education", quantity: 1, rate: 38000, tax_rate: 0 }
  - { description: "Photography", detail: "Per hour", quantity: 14.25, rate: 1600 }
  - { description: "Rebate on the signage", detail: "As agreed on 4 May", quantity: 1, rate: -50000, tax_rate: 25 }
  - { description: "Catering", detail: "For the opening", quantity: 60, rate: 245.125, tax_rate: 12.5 }
currency: SEK
discount_rate: 2.5
tax_label: Mervärdesskatt (moms)
tax_rate: 25
amount_paid: 500000
status: { value: paid, paid_on: 2026-06-02 }
bill_to:
  name: Birdorbs Paper Company of Northern Scandinavia AB
  attention: Kerning Malone, Accounts Payable and Purchasing
  address: |
    Box 88
    111 20 Stockholm
  tax_id: Momsregistreringsnummer SE 000000000001
from:
  name: Birdorbs Design Studio
  address: |
    214 Baseline Street, Suite 3
    Serifton, PA, USA
  email: accounts@design.birdorbs.example
  tax_id: VAT SE 000000000000
tax_details:
  supplied: 2026-05-18
  note: "The training day is exempt as vocational education. The brand guide is a printed book at the reduced rate, and the catering is taxed as food. The rebate follows the rate of the signage, and the discount is spread over every rate."
~~~

Thank you. The **signage** went up on Monday.
