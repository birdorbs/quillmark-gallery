~~~
$quill: security_report@0.1
$kind: main
title: Parts Catalogue
authors:
  - { name: Hubert Blaine Wolfeschlegelsteinhausenbergerdorff, role: Tester, email: "hubert.o'wolfeschlegelsteinhausenbergerdorff@informatics.uni.example" }
period_end: 2026-12-04
issued: 2026-12-08
version: "10.10"
status: draft
scope:
  - { target: "https://parts.example/items?id=1' OR '1'='1", detail: "The search page" }
~~~

~~~
$kind: finding
title: The search page runs what is typed into it
severity: high
cwe: "89"
affected:
  - "GET /items?id=1' OR '1'='1' -- "
  - "backup --all \"daily\" ..."
remediation: |
  # Now

  Turn the search page off.

  # Later

  Pass the number to the database as a parameter.
~~~

# Cause

The number in the address is pasted into the query.

~~~
$kind: finding
title: Error pages show the server's version
severity: low
remediation: |
  # Later

  Leave the version out.
~~~
