~~~
$quill: cover_letter@0.1
$kind: main
look: two_column
date: 2026-10-23
salutation: dear
closing: kind_regards
subject: Distinguished Engineer, Multi-Currency Settlement and Liquidity Platform (requisition 2026-ENG-00417-B)
enclosures:
  - Resume, four pages
  - "Continuous Reconciliation: Closing the Books Every Twelve Minutes"
  - Two letters of reference
to:
  name: Professor Bartholomew Featherstonehaugh-Nakamura
  greeted_as: Professor Featherstonehaugh-Nakamura
  title: Chief Architect and Senior Vice President, Settlement
  organization: Consolidated Lakes Exchange and Trust Corporation
  address: |
    2100 South Wacker Drive, Suite 4400
    Chicago, IL 60606
basics:
  name: Alexandria Catherine Montgomery-Vandersteen
  label: Principal Engineer, Payments Infrastructure and Settlement Systems
  email: alexandria.montgomery-vandersteen@longmail.example
  phone: +1 (612) 555-0119 ext. 4402
  url: https://www.montgomery-vandersteen.example/
  location:
    address: |
      2200 West River Parkway
      Unit 14B
    postal_code: "55406"
    city: Minneapolis
    region: Minnesota
    country_code: US
  profiles:
    - { network: GitHub, username: acmv, url: 'https://github.example/acmontgomeryvandersteen' }
    - { network: LinkedIn, username: acmv, url: 'https://linkedin.example/in/alexandria-montgomery-vandersteen' }
    - { network: Mastodon, username: '@acmv@payments.example' }
    - { network: Speaker Deck, username: acmv, url: 'speakers.example/acmv' }
  summary: |
    Engineer with eighteen years in payments and settlement, from a grain cooperative’s ledgers to a clearing house that moves $2.3 billion a day. I work where correctness, latency and regulation meet, and I am happiest when a five-hour batch becomes something nobody has to wait for.

    I write things down: every system I have led has a design record, a runbook and an **on-call rotation I am part of**.
~~~

Eighteen years ago I learned payments from a grain elevator. The farmer stood at the window, the scale ticket was in my hand, and the check would go out a week later because three offices had to agree on what the ticket said. Everything I have built since has been an attempt to shorten that week.

At Meridian Interbank Clearing I led the design of the instant-payments switch that now settles $2.3 billion a day for 340 banks and credit unions. The part nobody sees is the reconciliation behind it. We used to close the books in a batch that ran for 5 hours 40 minutes each night, and about 1,900 items were still open when the banks unlocked their doors. I replaced the batch with a ledger that checks itself continuously. The close takes 12 minutes, and on an ordinary morning fewer than 20 items are open.

Three things from that work bear on yours:

- **Migration without a flag day.** We moved every member from fixed-width files to ISO 20022 behind a translation layer, so that no bank had to change on a date we chose.
- **Incidents as a craft.** I wrote the command handbook nine teams use and ran fourteen game days against it. Mean time to recovery fell from 96 minutes to 21.
- **People.** I hired eleven engineers. Five were promoted within three years.

I should say what I have not done. I have never run a system outside North America, and your settlement windows in three currencies would be new to me. I have read your published operating rules twice, and I have a list of questions about what happens on a day when only one of the three central banks is open.

I would also want to keep a place on the on-call rotation. An architect who is never woken by the system starts to describe it as it was drawn, not as it runs.

If this is of interest, I could meet you in Chicago or by video in the first two weeks of November. Dr. Castellanos-Whitfield, our chief technology officer, knows that I am writing and is glad to speak with you.
