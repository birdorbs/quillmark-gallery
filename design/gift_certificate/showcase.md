# document :: Gift Certificate

~~~yaml
$quill: gift_certificate@0.2
vouchers:
  - recipient: Priya Raman
    value: 150
    code: CHB-7K4M-02
    giver: Aunt Meera
    message: Happy birthday. Order the cake you keep eyeing.
  - recipient: Łukasz Wiśniewski
    service: A five-course dinner for two
    code: CHB-9T2X-03
    giver: Everyone at the office
    message: Bring Zoë. She has the better appetite.
  - value: 75
    service: Toward dinner and a bottle from the cellar
    code: CHB-3H8R-04
issued: "2026-12-01"
accent: oxblood
terms: Good for any table, dish or bottle in the house. What you do not spend stays on the card.
redeem_at: chez.birdorbs.example/gift/{code}
from:
  name: Chez Birdorbs
  logo:
    src: images/logo.png
    alt: Chez Birdorbs
  address: 41 Mill Pond Road
  phone: 518-555-0137
  website: chez.birdorbs.example
~~~
