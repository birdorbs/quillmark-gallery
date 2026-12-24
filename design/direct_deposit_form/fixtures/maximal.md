~~~
$quill: direct_deposit_form@0.1
$kind: main
action: change
accounts:
  - bank_name: Kestrel Lake Area Credit Union
    routing: "000 000 000"
    account_number: "0000-0555-0187-65432"
    account_type: savings
    deposit: amount
    figure: 9999.99
  - bank_name: Thistledown Mutual Savings Bank
    routing: "000-000-000"
    account_number: "00000555014298765"
    account_type: checking
    deposit: percent
    figure: 33.5
  - bank_name: Wrenfield Cooperative Bank, N.A.
    routing: "000000000"
    account_number: "AB0000555019900"
    account_type: checking
    deposit: rest
verification: bank_letter
paper: us_letter
employee:
  name: Maximiliana Q. Oyelaran-Fetherston
  employee_id: TT-2026-0418
  department: Finishing & Recovery
employer:
  name: Tern & Thimble Upholstery & Restoration Ltd.
  logo:
    src: images/logo.png
    alt: Tern & Thimble logo, the letters T&T in a ring
  address: |
    2700 Old Bobbin Mill Road #4
    Ashford, VT 05601
  email: payroll@ternandthimble.example
  phone: (802) 555-0164
  form_number: PR-02 Direct deposit (rev. 2026)
  instructions: Hand this to Payroll, Room 2, with a voided check. Changes start on the first payday at least ten days later.
~~~
