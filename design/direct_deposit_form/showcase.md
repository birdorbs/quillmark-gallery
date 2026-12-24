~~~
$quill: direct_deposit_form@0.1
$kind: main
action: start
accounts:
  - bank_name: First Birdorbs Savings & Loan
    routing: "000000000"
    account_number: "000005550187"
    account_type: savings
    deposit: amount
    figure: 150
  - bank_name: First Birdorbs Savings & Loan
    routing: "000000000"
    account_number: "000005550142"
    account_type: checking
    deposit: rest
verification: voided_check
employee:
  name: Jim Helvetica
  employee_id: BP-0418
  department: Sales
employer:
  name: Birdorbs Paper Company
  logo:
    src: images/logo.png
    alt: Birdorbs Paper Company
  address: |
    12 Kestrel Business Park
    Serifton, PA
  email: payroll@birdorbs.example
  phone: (570) 555-0164
  form_number: PR-02 (rev. 2026-01)
  instructions: Return this form to Payroll with a voided check. Changes start on the first payday ten days after we get it.
~~~
