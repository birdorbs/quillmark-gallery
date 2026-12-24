~~~
$quill: services_agreement@0.1
$kind: main
effective: 2027-04-05
customer:
  name: Priya Raman
  title: Director of Engineering
  company: Birdorbs Systems
  notice_address: notices@systems.birdorbs.example
  signed: 2027-04-02
provider:
  name: Solveig Brannigan
  company: Solveig Brannigan
  notice_address: solveig@brannigan.example
  signed: 2027-04-01
statement_of_work:
  services: |
    Provider will review the firmware of Customer’s sensor line and advise Customer’s engineers on it.

    - A review of the code that runs on each sensor, one sensor a month
    - Answers to the engineers’ questions by email or call, up to four hours a week
  sow_term:
    starts: 2027-04-05
    ends: 2027-09-30
  deliverables:
    - name: Review note, one for each month
      requirements: Names every fault found in that month’s sensor code, with a tested correction for each.
  acceptance:
    value: required
    rejection_days: 5
    resubmission_days: 5
  time_of_assignment:
    value: other
    when: When Customer approves the Deliverable in writing, or uses it in a product it sells, whichever is first.
  third_party_materials: not_allowed
  fees:
    value: monthly
    monthly_fee: 4250
  currency: CHF
  invoicing: On the last day of each month, for that month.
  payment_days: 14
  customer_obligations: None
  insurance_minimums: None
key_terms:
  governing_law: The laws of Switzerland
  chosen_courts: The courts of the Canton of Zürich
  general_cap:
    value: multiple_of_fees
    multiple: 1.5
  increased_claims:
    value: none
  unlimited_claims: None
  provider_covered_claims: None
  customer_covered_claims: None
  additional_warranties: None
  customer_policies: None
  security_policy: None
  dpa: None
  termination_rights: Either party may terminate this Agreement by giving the other 30 days’ notice.
~~~
