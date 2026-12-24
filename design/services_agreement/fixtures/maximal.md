~~~
$quill: services_agreement@0.1
$kind: main
effective: 2027-09-30
customer:
  name: Dr. Wilhelmina Alexandrovna Featherstonehaugh-Castellanos, P.E.
  title: Executive Vice President for Global Procurement and Supplier Relations
  company: The Halden Buoy Works and Associated Marine Instrumentation Holding Company of New England, Inc.
  notice_address: |
    Office of the General Counsel
    1200 Old Customs House Wharf, Building C
    Fourth Floor, Suite 410
    Rockland, ME 04841
    legal-notices@haldenbuoy.example
  signed: 2027-09-28
provider:
  name: Desmond Oluwaseun Oyelaran
  title: Managing Member and Interim Head of Regulatory Affairs, Water Division
  company: Larkmoor Instruments LLC, a Vermont limited liability company
  notice_address: |
    410 Tannery Lane, Suite 2
    Burlington, VT 05401
  signed: 2027-09-30
statement_of_work:
  services: |
    Provider will design, build, calibrate and install the water-quality instruments for Customer’s fleet of forty lake and harbor buoys, and will support them through their first two seasons in the water.

    **Design.** Provider will adapt its dissolved-oxygen, turbidity and conductivity sensors to Customer’s hull, power supply and data logger. Customer’s engineers will review each design before Provider orders parts for it.

    **Installation.** Provider will fit the instruments at Customer’s yard in Rockland, in three groups:

    1. Eight buoys for the Chickawaukee Lake trial
    2. Sixteen buoys for the harbor authorities of the midcoast
    3. Sixteen buoys held in reserve, tested dry

    **Support.** Provider will answer a fault report within one business day and *will send a replacement within five* where the fault cannot be repaired by exchanging a part.
  sow_term:
    starts: 2027-10-04
    ends: 2029-10-31
  deliverables:
    - name: Work package 1, sensor driver for the second-generation data logger
      requirements: |
        Reads every sensor each ten minutes for thirty days without a fault, and records the fault where one happens.
        Delivered as source files with a written manual, and demonstrated to Customer’s engineers on a buoy in the water.
      due: 2028-04-15
    - name: Work package 2, calibration procedure and report
      requirements: |
        Readings within 0.2 mg/L of a laboratory reference at 5, 15 and 25 °C, for every sensor supplied.
        Delivered as source files with a written manual, and demonstrated to Customer’s engineers on a buoy in the water.
      due: 2028-05-15
    - name: Work package 3, mounting hardware drawings
      requirements: |
        Drawings in STEP and PDF form, with tolerances, for the marine-grade bracket and its fasteners.
        Delivered as source files with a written manual, and demonstrated to Customer’s engineers on a buoy in the water.
      due: 2028-06-15
    - name: Work package 4, telemetry link
      requirements: |
        Sends each reading to Customer’s server within one minute wherever the mooring has mobile coverage.
        Delivered as source files with a written manual, and demonstrated to Customer’s engineers on a buoy in the water.
      due: 2028-07-15
    - name: Work package 5, season report
      requirements: |
        All readings as CSV files, with an account of every gap longer than one hour and its cause.
        Delivered as source files with a written manual, and demonstrated to Customer’s engineers on a buoy in the water.
      due: 2028-08-15
    - name: Work package 6, sensor driver for the second-generation data logger
      requirements: |
        Reads every sensor each ten minutes for thirty days without a fault, and records the fault where one happens.
        Delivered as source files with a written manual, and demonstrated to Customer’s engineers on a buoy in the water.
      due: 2028-09-15
    - name: Work package 7, calibration procedure and report
      requirements: |
        Readings within 0.2 mg/L of a laboratory reference at 5, 15 and 25 °C, for every sensor supplied.
        Delivered as source files with a written manual, and demonstrated to Customer’s engineers on a buoy in the water.
      due: 2028-10-15
    - name: Work package 8, mounting hardware drawings
      requirements: |
        Drawings in STEP and PDF form, with tolerances, for the marine-grade bracket and its fasteners.
        Delivered as source files with a written manual, and demonstrated to Customer’s engineers on a buoy in the water.
      due: 2028-11-15
    - name: Work package 9, telemetry link
      requirements: |
        Sends each reading to Customer’s server within one minute wherever the mooring has mobile coverage.
        Delivered as source files with a written manual, and demonstrated to Customer’s engineers on a buoy in the water.
      due: 2028-03-15
    - name: Work package 10, season report
      requirements: |
        All readings as CSV files, with an account of every gap longer than one hour and its cause.
        Delivered as source files with a written manual, and demonstrated to Customer’s engineers on a buoy in the water.
      due: 2028-04-15
    - name: Work package 11, sensor driver for the second-generation data logger
      requirements: |
        Reads every sensor each ten minutes for thirty days without a fault, and records the fault where one happens.
        Delivered as source files with a written manual, and demonstrated to Customer’s engineers on a buoy in the water.
      due: 2028-05-15
    - name: Work package 12, calibration procedure and report
      requirements: |
        Readings within 0.2 mg/L of a laboratory reference at 5, 15 and 25 °C, for every sensor supplied.
        Delivered as source files with a written manual, and demonstrated to Customer’s engineers on a buoy in the water.
      due: 2028-06-15
    - name: Work package 13, mounting hardware drawings
      requirements: |
        Drawings in STEP and PDF form, with tolerances, for the marine-grade bracket and its fasteners.
        Delivered as source files with a written manual, and demonstrated to Customer’s engineers on a buoy in the water.
      due: 2028-07-15
    - name: Work package 14, telemetry link
      requirements: |
        Sends each reading to Customer’s server within one minute wherever the mooring has mobile coverage.
        Delivered as source files with a written manual, and demonstrated to Customer’s engineers on a buoy in the water.
      due: 2028-08-15
    - name: Work package 15, season report
      requirements: |
        All readings as CSV files, with an account of every gap longer than one hour and its cause.
        Delivered as source files with a written manual, and demonstrated to Customer’s engineers on a buoy in the water.
      due: 2028-09-15
  acceptance:
    value: required
    rejection_days: 365
    resubmission_days: 180
  time_of_assignment:
    value: on_payment
  third_party_materials: allowed
  fees:
    value: other
    terms: |
      $145 an hour for engineering, $90 an hour for testing and $60 an hour for travel, up to a total of $310,000 for the whole of this SOW.
      $4,150 for each set of instruments fitted and accepted, which covers its parts, its calibration and its share of the mooring hardware.
      The cost of freight and of the boat, at what Provider paid for each, with the receipt.
  currency: USD
  invoicing: On the last business day of each month, for the hours worked and the instruments accepted in that month, with a record of the hours by person and by work package. Freight and the boat are invoiced in the month Provider pays for them.
  payment_days: 45
  customer_obligations: |
    Lend Provider one complete buoy, with its data logger and mooring, by October 11, 2027, and leave it with Provider until the last Deliverable is accepted.
    Give Provider’s staff access to the Rockland yard on business days, and to a boat with a qualified operator on the days the parties agree.
    Answer a written question about the hull, the power supply or the data logger within three business days.
  insurance_minimums: |
    Each party: commercial general liability, $1,000,000 for each occurrence and $2,000,000 in total.
    Provider: professional liability, $2,000,000 for each claim; workers’ compensation as the law requires.
    Customer: marine liability, $5,000,000 for each occurrence, covering Provider’s staff while they are aboard.
key_terms:
  governing_law: The laws of the Commonwealth of Massachusetts, U.S.A.
  chosen_courts: The Business Litigation Session of the Superior Court, Suffolk County, and the United States District Court for the District of Massachusetts
  general_cap:
    value: fixed_amount
    amount: 1250000
  increased_claims: |
    A breach of Section 3 (Privacy & Security) by either party, including a breach of the DPA or of the Security Policy named below.
    A breach of Section 11 (Confidentiality), other than one that concerns only the existence of this Agreement.
    A party’s failure to carry the insurance that Section 10 (Insurance) requires while the Services are performed at Customer’s moorings.
  increased_cap:
    value: fixed_amount
    amount: 5000000
  unlimited_claims: |
    Fraud or willful misconduct by either party, including a breach of the DPA or of the Security Policy named below.
    A breach of Section 11 (Confidentiality), other than one that concerns only the existence of this Agreement.
    A party’s failure to carry the insurance that Section 10 (Insurance) requires while the Services are performed at Customer’s moorings.
  provider_covered_claims: |
    Any claim that a Deliverable or a Pre-Existing Material, used as this Agreement allows, infringes someone else’s patent, copyright, trademark or trade secret.
    Any claim for injury to a person or damage to a vessel caused by Provider’s staff while they are aboard or at the Rockland yard.
  customer_covered_claims: |
    Any claim that Customer Materials, used as this Agreement allows, infringe someone else’s patent, copyright, trademark or trade secret.
    Any claim by a harbor authority that a buoy left its mooring, unless instruments that Provider fitted caused it.
  additional_warranties: |
    Each party will keep current every license and permit it needs to work on navigable waters.
    Each party will train the staff it sends aboard in the use of life jackets and radios.
  customer_policies: |
    Halden Contractor Safety Rules, dated January 4, 2027, attached.
    Halden Yard Access Rules, edition 7, at https://haldenbuoy.example/policies/contractors/yard-access-rules-edition-7
  security_policy: Larkmoor Information Security Policy, version 3.2, dated June 1, 2027, attached.
  dpa: Data Processing Agreement between the parties dated September 1, 2027.
  termination_rights: Customer may terminate this Agreement by giving 60 days’ notice if the harbor authorities withdraw from the program.
~~~
