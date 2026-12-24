~~~
$quill: resume_two_column@0.1
$kind: main
work:
  - name: Lakehead Freight Systems
    position: Staff Software Engineer
    location: Minneapolis, MN
    start_date: 2022-03
    highlights:
      - Lead the six-engineer routing team, whose dispatch service plans 41,000 truckloads a day at 99.98% availability.
      - Rewrote the load-matching solver as an incremental Rust service; median match time fell from 14 minutes to 9 seconds.
      - Set the company’s service-level objectives and on-call practice; paged incidents fell from 31 a quarter to 8 within a year.
      - Mentored four engineers to senior; two now lead teams of their own.
  - name: Lakehead Freight Systems
    position: Senior Software Engineer
    location: Minneapolis, MN
    start_date: 2019-06
    end_date: 2022-03
    highlights:
      - Designed the event pipeline that replaced hourly polling of carrier feeds; status latency fell from 55 minutes to 20 seconds.
      - Split the rating engine out of the billing monolith; tariff changes now ship weekly, not quarterly.
      - Cut PostgreSQL spend by 38% by partitioning 4 TB of shipment history and archiving cold years.
  - name: Tamarack Health Analytics
    description: claims analytics for regional health plans
    position: Software Engineer
    location: Madison, WI
    start_date: 2016-08
    end_date: 2019-05
    highlights:
      - Built the claims-ingestion service that normalizes 1.2 million records a night from 14 payer formats.
      - Sped up the risk-adjustment report from 6 hours to 22 minutes by replacing row-by-row scoring with set-based SQL.
  - name: Prairie Mutual Insurance
    position: Data Analyst
    location: Des Moines, IA
    start_date: 2014-06
    end_date: 2016-07
    highlights:
      - Automated the weekly loss-ratio report in Python, which exposed a mispriced auto tier worth $1.4M a year.
      - Built the first claims dashboard adopted by all 12 regional managers.
education:
  - institution: Northern Plains Institute of Technology
    study_type: M.S.
    area: Computer Science
    start_date: "2017"
    end_date: "2019"
  - institution: St. Croix State University
    study_type: B.S.
    area: Mathematics
    start_date: "2010"
    end_date: "2014"
    score: summa cum laude
skills:
  - name: Languages
    keywords:
      - Rust
      - Go
      - Python
      - SQL
      - TypeScript
  - name: Data
    keywords:
      - PostgreSQL
      - Kafka
      - Flink
      - ClickHouse
      - dbt
  - name: Infrastructure
    keywords:
      - Kubernetes
      - Terraform
      - AWS
      - OpenTelemetry
  - name: Practice
    keywords:
      - system design
      - incident response
      - technical writing
      - mentoring
projects:
  - name: Waybill
    url: https://waybill.example
    roles:
      - Creator and maintainer
    start_date: 2021-02
    description: An open-source Rust parser for X12 freight messages, in production at some thirty carriers, with 46 contributors.
certificates:
  - name: Certified Kubernetes Administrator
    issuer: Cloud Guild
    date: 2023-05
awards:
  - title: Best Paper
    awarder: Midwest Systems Conference
    date: 2024-09
publications:
  - name: Incremental Load Matching at Freight Scale
    publisher: Midwest Systems Conference
    release_date: 2024-09
    url: https://midwestsystems.example/2024/load-matching
languages:
  - language: English
    fluency: native
  - language: Norwegian
    fluency: conversational
interests:
  - name: Cross-country skiing
  - name: Radio repair
section_order:
  - work
  - skills
  - projects
  - education
basics:
  name: Naomi Halvorsen
  label: Staff Software Engineer
  email: naomi@halvorsen.example
  phone: (612) 555-0147
  location:
    city: Minneapolis
    region: MN
    country_code: US
    postal_code: "55401"
    address: 418 North 3rd Street, Apt 5
  profiles:
    - network: GitHub
      username: naomih
      url: https://github.example/naomih
    - network: LinkedIn
      username: naomih
      url: https://linkedin.example/in/naomih
  summary: Backend engineer with twelve years in insurance, health and freight data, most of them spent making slow, batch-shaped systems fast and incremental. I lead by writing the design down first and staying on call for what I ship.
~~~
