~~~
$quill: statement_of_work@0.1
$kind: main
title: A Second Season on the Lake
governed_by:
  value: master_agreement
  agreement: Services Agreement
  dated: 2027-02-22
  prevails: statement_of_work
services: Provider will run its sensor on Customer's lake buoy for a second season and report what it finds.
deliverables:
  - { name: Mid-season readings, due: 2028-07-14 }
  - { name: Season report, requirements: "All readings as CSV files, with a written account of every gap longer than one hour.", due: 2028-10-13 }
acceptance: not_required
fees:
  value: other
  terms: |
    $145 an hour for work on the water, in the first and the last month.
    A fixed amount for each of the two reports, as below.
currency: CAD
milestones:
  - { milestone: Mid-season readings delivered, due: 2028-07-14, amount: 3000 }
  - { milestone: Season report delivered, due: 2028-10-13, amount: 5200 }
customer_obligations: Customer will lend Provider one buoy by April 28, 2028, and give it access to the mooring.
provider_obligations: None
assumptions:
  - The buoy's data logger is the one used in the first season.
sow_term: { starts: 2028-05-01, ends: 2028-10-13 }
customer: { company: "Halden Buoy Works, Inc." }
provider: { company: Larkmoor Instruments LLC }
~~~
