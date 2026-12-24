~~~
$quill: security_report@0.1
$kind: main
title: Hold Console Network
subtitle: Penetration test before the extension to six transfer points
organization: Birdorbs Systems
logo:
  src: images/logo.png
  alt: Birdorbs Systems
prepared_for: Birdorbs Transit
authors:
  - { name: Wen Castellane, role: Security Engineer, email: wen@systems.birdorbs.example }
period_start: 2026-11-30
period_end: 2026-12-04
issued: 2026-12-08
approach: grey_box
number: SYS-SEC-2026-007
version: "1.0"
status: final
marking: Client confidential
summary: |
  Outsiders cannot get in, but the system trusts its own consoles too much. Anyone holding one bus's console can switch off the hold light on every other bus. Riders would miss connections, and nobody would see why.

  Fix F-02 before the 42 new consoles go in. The rest is planned work.
scope:
  - { target: https://console.systems.birdorbs.example/v2, detail: "The interface, on the test system" }
  - { target: https://admin.systems.birdorbs.example, detail: "The administration site, with a dispatcher's account" }
  - { target: 10.20.0.0/24, detail: "The console network at the Mill Road depot" }
  - { target: Hold console 3.4, detail: "Two on the bench, as buses 114 and 207" }
out_of_scope:
  - "The vehicle location feed, which was tested in May"
  - Physical attacks on a console fitted in a bus
  - Flooding the service with traffic, since the test system shares its network with the live one
methodology: |
  Testing followed the *OWASP Web Security Testing Guide*, by hand, from one ordinary console and one dispatcher's account, without the source code. Severity is our judgement of the harm to the bus service. The CVSS score beside it describes the flaw anywhere, and the two can differ.

  No live bus was touched. The critical finding was reported within the hour.
strengths:
  - A certificate taken from a wiped console was refused.
  - Every hold and release is logged with the console that asked for it.
  - If the network fails, the light goes out by itself after 90 seconds.
~~~

~~~
$kind: finding
title: Default password on the gateway
severity: critical
status: fixed
retested_on: 2026-12-03
cvss_vector: CVSS:3.1/AV:A/AC:L/PR:N/UI:N/S:C/C:H/I:H/A:H
cwe: CWE-1392 Use of Default Credentials
affected: [10.20.0.4]
evidence: |
  The account printed in the maker's manual opened a root shell:

  ```text
  $ ssh service@10.20.0.4
  service@10.20.0.4's password: [removed]
  Last login: Mon Mar  2 09:14:07 2026 from 10.20.0.1

  root@gw-millroad:~#
  ```
remediation: |
  The account was removed on December 2, and we confirmed on December 3 that it is gone. Add a check for the maker's accounts to the installation script, so that the next gateway does not bring them back.
~~~

The gateway joins the depot's consoles to the prediction service. It still held the service account it left the factory with. Anyone on the depot's network could log in with the published password and take over the gateway, and through it every console that parks there overnight.

~~~
$kind: finding
title: Any console controls every light
severity: high
status: open
cvss_vector: CVSS:3.1/AV:N/AC:L/PR:L/UI:N/S:U/C:N/I:H/A:L
cwe: CWE-639 Authorization Bypass Through User-Controlled Key
affected:
  - PUT and DELETE /v2/buses/{bus}/hold
evidence: |
  With the certificate of bus 114, the light on bus 207 went out within a second:

  ```http
  DELETE /v2/buses/207/hold HTTP/1.1
  X-Console-Certificate: CN=bus-114
  Authorization: Bearer [removed]

  HTTP/1.1 200 OK

  {"bus": 207, "hold": null, "cleared_by": "bus-114"}
  ```
remediation: |
  Take the bus from the console's certificate and refuse a request that names another. Until then, alert when `cleared_by` differs from the bus.
references:
  - "OWASP API Security Top 10, [API1:2023 Broken Object Level Authorization](https://owasp.org/API-Security/editions/2023/en/0xa1-broken-object-level-authorization/)"
~~~

The server checks that a request comes from a paired console, but not that it names the console's own bus. Whoever holds one console can clear the hold on any bus, or keep one waiting at every stop.

~~~
$kind: finding
title: Breached passwords are accepted
severity: medium
status: open
cvss_vector: CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:L/I:L/A:N
cwe: CWE-521 Weak Password Requirements
affected: ["https://admin.systems.birdorbs.example/login"]
evidence: |
  | Password tried | Accepted |
  | :-- | :-- |
  | One from a public list of breached passwords | Yes |
  | Eight characters, all the same | Yes |
  | Seven characters | No |

  The page allowed 500 wrong attempts on one account in ten minutes.
remediation: |
  Check new passwords against a list of breached ones, ask for twelve characters or more, and slow down after five wrong attempts.
~~~

The administration site asks only for eight characters. A dispatcher's account can be opened by trying passwords that leaked from other sites, and it shows where every bus is and which ones are being held.

~~~
$kind: finding
title: Console certificates last ten years
severity: medium
status: open
cvss_vector: CVSS:3.1/AV:P/AC:L/PR:N/UI:N/S:U/C:L/I:H/A:N
cwe: CWE-324 Use of a Key Past its Expiration Date
affected: [Hold console 3.4]
remediation: |
  Issue certificates for one year, renew the 38 in use by the end of March, and withdraw one on the day its console is reported lost.
~~~

A console that is stolen, sold or lost in a drawer can speak for its bus until 2036. The 38 fitted for the pilot all carry such a certificate, and nobody keeps a list of the ones withdrawn.

~~~
$kind: finding
title: Sessions outlive signing out
severity: low
status: open
cvss_vector: CVSS:3.1/AV:L/AC:H/PR:N/UI:R/S:U/C:L/I:L/A:N
cwe: CWE-613 Insufficient Session Expiration
affected: ["https://admin.systems.birdorbs.example/logout"]
remediation: End the session on the server when a person signs out.
~~~

Signing out clears the browser and not the server. On a shared computer in the control room, a session copied before the sign-out worked for another hour.

~~~
$kind: finding
title: Server version in error pages
severity: informational
status: risk_accepted
affected: ["https://admin.systems.birdorbs.example/*"]
~~~

A page that does not exist names the web server and its version. Birdorbs Transit accepts this, since the servers are patched every week.
