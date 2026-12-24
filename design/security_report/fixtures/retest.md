~~~
$quill: security_report@0.1
$kind: main
title: Hold Console Interface
subtitle: Retest after the January release
organization: Birdorbs Systems
prepared_for: Birdorbs Transit
authors:
  - { name: Wen Castellane, role: Security Engineer, email: wen@systems.birdorbs.example }
  - { name: Tomás Okafor, role: Staff Engineer }
period_start: 2027-01-18
period_end: 2027-01-20
issued: 2027-01-22
approach: white_box
number: SYS-SEC-2027-001
version: "2.0"
status: in_review
marking: Client confidential
cover_page: true
summary: |
  The two worst findings of December are fixed. What remains needs planned work and no emergency.
scope:
  - { target: https://console.systems.birdorbs.example/v2, detail: "Release 2027.1, on the test system" }
  - { target: https://admin.systems.birdorbs.example }
  - { target: 10.20.0.0/24, detail: The depot's console network }
methodology: |
  Each finding of report SYS-SEC-2026-007 was tried again as it was first found, and then with variations.
strengths:
  - The fix for F-01 was made in one place that every address passes through.
~~~

~~~
$kind: finding
title: Error pages show the server's version
number: F-06
severity: informational
status: risk_accepted
affected: ["https://admin.systems.birdorbs.example/*"]
~~~

A page that does not exist names the web server and its version. Birdorbs Transit accepts this, since the servers are patched every week.

~~~
$kind: finding
title: One console can control the hold light of any bus
number: F-01
severity: high
status: fixed
retested_on: 2027-01-19
cvss_score: 7.1
cvss_vector: CVSS:3.1/AV:N/AC:L/PR:L/UI:N/S:U/C:N/I:H/A:L
cwe: CWE-639 Authorization Bypass Through User-Controlled Key
affected: ["DELETE /v2/buses/{bus}/hold"]
evidence: |
  A console that names another bus is now refused with `403 Forbidden`, and the attempt raises an alert.
remediation: Nothing more to do.
~~~

The server did not check that a console belonged to the bus named in the address.

~~~
$kind: finding
title: The administration site accepts passwords found in public breaches
number: F-03
severity: medium
status: open
cvss_score: 6.9
cvss_vector: CVSS:4.0/AV:N/AC:L/AT:N/PR:N/UI:N/VC:L/VI:L/VA:N/SC:N/SI:N/SA:N
cwe: CWE-521
affected: ["https://admin.systems.birdorbs.example/login"]
evidence: |
  | Password | Accepted |
  | :-- | :-- |
  | One from a public list of breached passwords | Yes |
  | Eight characters, all the same | Yes |
  | Seven characters | No |
remediation: |
  Check new passwords against a list of breached ones, and ask for twelve characters or more.
~~~

Accounts can be opened by trying passwords that leaked from other sites.

~~~
$kind: finding
title: A default account is left on the console gateway
number: F-02
severity: critical
status: fixed
retested_on: 2027-01-18
cvss_score: 10
cwe: CWE-1392 Use of Default Credentials
affected: [10.20.0.4, 10.20.0.5]
remediation: Keep the check for default accounts in the installation script.
~~~

The gateway in both depots accepted the maker's published account. It has been removed from both.

~~~
$kind: finding
title: Certificates last ten years
number: F-04
severity: medium
status: partly_fixed
retested_on: 2027-01-20
cvss_score: 4.8
remediation: Renew the 38 older certificates by the end of March.
~~~

New consoles get a certificate for one year. Those already fitted keep the old ones.

~~~
$kind: finding
title: A signed-out session stays valid for an hour
number: F-05
severity: low
cvss_score: 3.1
cwe: CWE-613 Insufficient Session Expiration
remediation: End the session on the server when a person signs out.
~~~
