~~~
$quill: resume_two_column@0.1
$kind: main
paper: a4
section_order: [work, projects, skills, education, publications, certificates, awards, volunteer, languages, interests, references]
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
work:
  - name: Meridian Interbank Clearing and Settlement Corporation of the Upper Midwest
    description: a member-owned clearing house for 340 community banks and credit unions
    position: "Principal Engineer, Real-Time Payments Platform and Settlement Infrastructure"
    location: Minneapolis–Saint Paul, MN (hybrid)
    start_date: "2021-01"
    url: https://employer0.example
    summary: Technical lead for a group of four teams and thirty-one engineers, reporting to the chief technology officer, with a seat on the member banks’ operations council.
    highlights:
      - "Led the design of the instant-payments switch that settles **$2.3 billion a day** across 340 institutions, with a 99.995% availability target met in every quarter since launch and a median end-to-end latency of 410 milliseconds."
      - "Replaced the overnight reconciliation batch with continuous double-entry verification; the nightly close shrank from 5 hours 40 minutes to 12 minutes, and unreconciled items at open fell from about 1,900 to fewer than 20."
      - "Wrote the incident-command handbook adopted by all nine engineering teams, then ran 14 game days against it; mean time to recovery fell from 96 minutes to 21."
      - "Negotiated the message-format migration from the legacy fixed-width files to ISO 20022 with *every* member bank’s vendor, and shipped a translation layer so that none had to change on a fixed date."
      - "Hired and coached eleven engineers, five of whom were promoted to senior or staff within three years."
  - name: Meridian Interbank Clearing and Settlement Corporation of the Upper Midwest
    description: a member-owned clearing house for 340 community banks and credit unions
    position: "Staff Engineer"
    location: Minneapolis–Saint Paul, MN (hybrid)
    start_date: "2018-03"
    end_date: "2021-01"
    highlights:
      - "Merged two settlement ledgers of 61 million accounts into one over a single holiday weekend, with a rehearsed rollback that was never needed."
      - "Moved the member-bank interface from nightly file drops to a versioned API; 212 of 340 banks switched in the first year and support calls about missing files stopped."
      - "Introduced property-based tests for every posting rule, which found eleven rounding faults in code that had run since 1998."
      - "Chaired the architecture review for three years and cut the wait for a decision from a month to four working days."
  - name: Meridian Interbank Clearing and Settlement Corporation of the Upper Midwest
    description: a member-owned clearing house for 340 community banks and credit unions
    position: "Senior Engineer"
    location: Minneapolis–Saint Paul, MN (hybrid)
    start_date: "2016-10"
    end_date: "2018-03"
    highlights:
      - "Built the liquidity dashboard the treasury desk opens each morning, replacing a spreadsheet that took two analysts an hour to refresh."
      - "Tuned the clearing database’s partitioning and vacuum schedule; the largest query fell from 48 seconds to 1.6 and the planned $900,000 hardware purchase was cancelled."
      - "Carried the pager for the settlement window every third week, and wrote the runbooks the current rotation still uses."
  - name: Meridian Interbank Clearing and Settlement Corporation of the Upper Midwest
    position: Engineer
    start_date: "2015-09"
    end_date: "2016-10"
    highlights:
      - "Joined as the ninth engineer and took over the cheque-image archive, 400 million items that every member bank must be able to retrieve for seven years."
      - "Replaced its tape rotation with replicated object storage; a retrieval that took a courier and two days now takes under a second."
      - "Answered the examiners’ data requests for two consecutive audits, neither of which returned a finding."
      - "Rebuilt the holiday calendar that decides which day a payment settles, after finding that two states’ bank holidays had been entered by hand since 2003."
      - "Kept the archive’s index consistent through a data-centre move, verifying every one of its 400 million entries against the stored image before the old site closed."
  - name: Meridian Interbank Clearing and Settlement Corporation of the Upper Midwest
    position: Associate Engineer
    start_date: "2015-06"
    end_date: "2015-09"
    highlights:
      - "Completed the ten-week rotation through operations, treasury and compliance, and wrote the guide the next intake was given."
  - name: Halden & Voss Actuarial Consultants
    position: "Software Engineer"
    location: Chicago, IL
    start_date: "2012-08"
    end_date: "2015-05"
    url: https://employer3.example
    summary: One of three programmers among forty actuaries.
    highlights:
      - "Wrote the mortality-projection engine that prices 70% of the firm’s pension work, checked line by line against the partners’ published tables."
      - "Replaced a tangle of 230 macros with one tested Python package; a valuation that took a week of evenings now runs over lunch."
      - "Presented results to six client boards alongside the lead actuary."
  - name: Red Cedar Agricultural Cooperative
    description: grain marketing for 4,100 member farms
    position: "Systems Analyst"
    location: Fargo, ND
    start_date: "2010"
    end_date: "2012"
    url: https://employer4.example
    highlights:
      - "Put weighbridge tickets, moisture tests and payments into one database, so that a farmer’s cheque went out the day after delivery and not the week after."
      - "Trained staff at nine elevators, two of them reachable only by gravel road in spring, and answered the help line through two harvests."
      - "Found and corrected $310,000 in duplicated storage charges going back four seasons."
  - name: Self-employed
    position: "Contract Developer"
    location: Remote
    start_date: "2008-06"
    end_date: "2010-01"
    url: https://employer5.example
    highlights:
      - "Delivered inventory and invoicing tools for seven small manufacturers, each to a fixed price."
      - "Maintained a county library’s catalogue through its move to a shared regional system."
projects:
  - name: Ledgerline
    url: https://ledgerline.example/docs/getting-started
    roles: [Creator, Lead maintainer, Release manager]
    start_date: 2014-02
    entity: Meridian Interbank Clearing
    description: An open-source double-entry ledger library with property-tested invariants, used by eleven clearing houses and payment processors to check that every debit has its credit before a batch may close.
    highlights:
      - "Maintained through 47 releases with no breaking change to stored data."
      - "Adopted as the reference implementation by the Midwest Payments Forum’s working group on reconciliation."
    keywords: [Rust, PostgreSQL, property-based testing, ISO 20022, double-entry accounting]
  - name: Tallybook
    url: https://tallybook.example/docs/getting-started
    roles: [Creator, Lead maintainer, Release manager]
    start_date: 2016-03
    description: A command-line bookkeeping tool that reads and writes plain text, for clubs and small charities that want their accounts to outlive any program.
    highlights:
      - "Ships in the package repositories of four Linux distributions."
      - "Translated into nine languages by its users."
    keywords: [Rust, plain-text accounting, localization]
  - name: Grainpost
    url: https://grainpost.example/docs/getting-started
    roles: [Creator, Lead maintainer, Release manager]
    start_date: 2018-04
    entity: Red Cedar Agricultural Cooperative
    end_date: 2019-11-30
    description: A message queue small enough to run on the elevator office’s one computer, which kept tickets safe through rural power cuts and sent them on when the line came back.
    highlights:
      - "Ran at all nine elevators until the cooperative merged in 2019."
    keywords: [C, SQLite, embedded Linux]
skills:
  - name: Languages
    level: expert
    keywords: ["Rust", "Java", "Kotlin", "Python", "SQL", "PL/pgSQL", "TypeScript", "COBOL (reading)", "Bash"]
  - name: Payments
    keywords: ["ISO 20022", "ISO 8583", "ACH", "RTP", "FedNow", "card clearing", "settlement", "reconciliation", "liquidity management", "fraud scoring"]
  - name: Data and messaging
    level: advanced
    keywords: ["PostgreSQL", "CockroachDB", "Kafka", "Pulsar", "Debezium", "ClickHouse", "Parquet"]
  - name: A deliberately long skill group name that runs on
    keywords: ["Kubernetes", "Terraform", "AWS", "hardware security modules", "OpenTelemetry"]
  - name: Practice
    keywords: ["incident command", "capacity planning", "design review", "regulatory examination", "technical writing", "mentoring"]
  - name: Public speaking
education:
  - institution: University of the Northern Lakes, Graduate School of Computing and Information Science
    study_type: Master of Science
    area: Distributed Systems and Database Theory
    start_date: 2006-09
    end_date: 2008-05
    score: GPA 3.94/4.00, thesis with distinction
    courses: [Distributed Algorithms, Transaction Processing, Formal Verification, Queueing Theory, Cryptographic Protocols]
    url: https://unl.example
  - institution: Carrow College
    study_type: B.S.
    area: Mathematics
    start_date: "2002"
    end_date: "2006"
    score: magna cum laude
  - institution: Twin Ports Evening Institute
    area: Certificate in Financial Accounting
    end_date: "2011"
publications:
  - name: "Continuous Reconciliation: Closing the Books Every Twelve Minutes"
    publisher: Proceedings of the Midwest Symposium on Financial Systems Engineering
    release_date: "2022-10-14"
    url: https://papers.example/2022-10-14
    summary: How a clearing house replaced its nightly batch with incremental verification, and what broke along the way.
  - name: "What ISO 20022 Does Not Tell You"
    publisher: Payments Engineering Quarterly
    release_date: "2020-03"
    url: https://papers.example/2020-03
  - name: "Game Days for Money Movers"
    publisher: North Star Reliability Conference
    release_date: "2019"
    url: https://papers.example/2019
certificates:
  - { name: Accredited Payments Risk Professional, issuer: Midwest Payments Forum, date: 2019-04, url: 'https://mpf.example/verify/88213' }
  - { name: Certified Kubernetes Administrator, issuer: University of Birdorbs, date: '2021' }
  - { name: Certified Information Systems Auditor, issuer: Institute of Systems Audit and Assurance Professionals of North America, date: 2016-11 }
awards:
  - { title: Founders’ Medal for Engineering, awarder: Meridian Interbank Clearing, date: '2023', summary: 'Given once a year by a vote of the member banks, for the instant-payments switch.' }
  - { title: Best Paper, awarder: Midwest Symposium on Financial Systems Engineering, date: 2022-10 }
volunteer:
  - organization: North Side Free Tax Clinic
    position: Site Coordinator
    start_date: "2017"
    url: https://taxclinic.example
    summary: Run the Saturday clinic each filing season.
    highlights:
      - "Prepared or reviewed 1,240 returns over eight seasons, recovering $2.1 million in refunds for households under the income limit."
  - organization: North Side Free Tax Clinic
    position: Volunteer Preparer
    start_date: "2014"
    end_date: "2017"
  - organization: Girls Who Compute, Minnesota Chapter
    position: Mentor
    start_date: 2012-09
    end_date: 2014-06
    highlights:
      - "Taught a weekly programming class for sixteen middle-school students."
languages:
  - { language: English, fluency: native }
  - { language: Dutch, fluency: fluent }
  - { language: German, fluency: professional working }
  - { language: Ojibwe, fluency: beginner }
interests:
  - { name: Long-distance skating, keywords: [marathon ice skating, the 200 km Elfstedentocht alternative on the Weissensee] }
  - { name: Letterpress printing, keywords: [a 1912 Chandler & Price platen press] }
  - { name: Sourdough }
references:
  - name: Dr. Ibrahim Castellanos-Whitfield, Chief Technology Officer, Meridian Interbank Clearing
    reference: Alexandria is the engineer I ask when the answer has to be right the first time. She rebuilt the system our member banks trust most, and she did it without a single missed settlement window.
  - name: Marguerite Lindqvist, Partner, Halden & Voss
    reference: Available on request at marguerite.lindqvist@haldenvoss.example.
~~~
