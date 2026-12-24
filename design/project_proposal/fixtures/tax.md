~~~
$quill: project_proposal@0.1
$kind: main
title: Ein neues Buchungssystem für die Werkstatt
schedule:
  - { stage: Aufnahme, starts: 2026-11-02, ends: 2026-11-20 }
  - { stage: Entwicklung, starts: 2026-11-23, ends: 2027-06-30 }
  - { stage: Abnahme, ends: 2027-07-15 }
  - { stage: Betreuung, starts: 2027-07-16, ends: 2028-01-31 }
items:
  - { description: Konzept und Entwurf, detail: Tage, quantity: 12.5, rate: 940.5 }
  - { description: Entwicklung, detail: Tage, quantity: 64, rate: 940.5 }
  - { description: Einführung, rate: 0 }
  - { description: Nachlass für die Zusammenarbeit, rate: -2500 }
options:
  - { description: Schulung vor Ort, detail: Tage, quantity: 2, rate: 1180 }
  - { description: Betreuung am Telefon, detail: "Monate, Februar bis Juli 2028", quantity: 6, rate: 95.75 }
  - { description: Übergabe der Quelltexte, rate: 0 }
  - { description: Anbindung an die Buchhaltung }
currency: EUR
tax_label: MwSt.
tax_rate: 19
issued: 2026-10-05
valid_until: 2026-10-30
version: "2"
paper: a4
to:
  name: Jörg Überall Fahrradwerkstatt GmbH & Co. KG
  signer: Jörg Überall
from:
  name: Friederike Sandvoß Softwareentwicklung
  address: |
    Kastanienhof 12
    04107 Leipzig
  tax_id: USt-IdNr. DE000000000
~~~
