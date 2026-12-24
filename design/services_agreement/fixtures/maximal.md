~~~
$quill: services_agreement@0.1
$kind: main
effective: 2027-09-30
customer:
  name: Dr. Wilhelmina Alexandrovna Featherstonehaugh-Castellanos, P.E.
  title: Executive Vice President for Global Procurement and Supplier Relations
  company: The Birdorbs Paper Company and Associated Stationery Supply Holding Company of New England, Inc.
  notice_address: |
    Office of the General Counsel
    1200 Old Customs House Wharf, Building C
    Fourth Floor, Suite 410
    Rockland, ME 04841
    legal-notices@birdorbs.example
  signed: 2027-09-28
provider:
  name: Priya Raman
  title: Director of Engineering and Interim Head of Regulatory Affairs, Water Division
  company: Birdorbs Systems LLC, a Washington limited liability company
  notice_address: |
    410 Tidemark Street, Floor 6
    Port Calloway, WA 98013
  signed: 2027-09-30
statement_of_work:
  services: |
    Provider will design, build, calibrate and install the air-quality instruments for Customer’s forty warehouse and showroom bays, and will support them through their first two seasons in service.

    **Design.** Provider will adapt its humidity, temperature and dust sensors to Customer’s racking, power supply and data logger. Customer’s engineers will review each design before Provider orders parts for it.

    **Installation.** Provider will fit the instruments at Customer’s warehouse in Serifton, in three groups:

    1. Eight buoys for the Kestrel Business Park trial
    2. Sixteen bays for the showrooms of the river towns
    3. Sixteen bays held in reserve, tested empty

    **Support.** Provider will answer a fault report within one business day and *will send a replacement within five* where the fault cannot be repaired by exchanging a part.
  sow_term:
    starts: 2027-10-04
    ends: 2029-10-31
  deliverables:
    - name: Hull and power survey
      requirements: |
        Measurements of the racking, the lighting and the power supply of three bays chosen by Customer.
        States the space, weight and current left for the instruments on each.
      due: 2027-11-15
    - name: Sensor design, relative humidity
      requirements: |
        Drawings, parts list and wiring diagram for the sensor as adapted to Customer’s racking.
        States the power it draws at rest and while reading.
      due: 2027-12-17
    - name: Sensor design, temperature and dust
      requirements: |
        Drawings, parts list and wiring diagram for both sensors in one housing.
        States how the housing is cleaned without a diver.
      due: 2028-01-21
    - name: Mounting bracket drawings
      requirements: |
        Drawings in STEP and PDF form, with tolerances, for the warehouse-grade bracket and its fasteners.
        A bay in Customer’s warehouse carries the first bracket without a change to the racking.
      due: 2028-02-18
    - name: Sensor driver for the second-generation data logger
      requirements: |
        Source code and manual. Reads every sensor each ten minutes for thirty days without a fault.
        Records the time and the cause where a reading fails.
      due: 2028-03-17
    - name: Telemetry link
      requirements: |
        Sends each reading to Customer’s server within one minute wherever the building has mobile coverage.
        Keeps thirty days of readings and sends them when coverage returns.
      due: 2028-04-14
    - name: Calibration procedure
      requirements: |
        Written steps that Customer’s technicians can follow in Customer’s own laboratory, with the solutions and equipment to buy.
        Two technicians calibrate one sensor from it unaided.
      due: 2028-04-28
    - name: Instruments for the eight Kestrel Business Park bays
      requirements: |
        Fitted, sealed and tested at the Rockland yard before launch.
        Readings within 2 points of a laboratory reference at 30, 50 and 70% relative humidity.
      due: 2028-05-19
    - name: Warehouse trial report
      requirements: |
        All readings from the first ninety days as CSV files, with an account of every gap longer than one hour and its cause.
        Lists each change to make before the showroom bays are fitted.
      due: 2028-09-15
    - name: Revised drawings and driver
      requirements: |
        The changes that the warehouse trial report lists, made and tested in one warehouse bay for fourteen days.
      due: 2028-11-17
    - name: Instruments for the sixteen showroom bays
      requirements: |
        Fitted, sealed and tested at the Rockland yard before launch.
        Readings within 2 points of a laboratory reference at 30, 50 and 70% relative humidity.
      due: 2029-03-30
    - name: Instruments for the sixteen reserve bays
      requirements: |
        Fitted and tested empty at the Serifton warehouse, and packed so that a bay can be opened within two days.
      due: 2029-05-18
    - name: Service manual
      requirements: |
        Covers cleaning, fault finding and the exchange of every part that Customer can replace itself.
        Printed copies for two workboats, on paper that stands water.
      due: 2029-06-15
    - name: Training for Customer’s technicians
      requirements: |
        Two days at the Rockland yard for up to six people, with the slides and the exercises to keep.
      due: 2029-06-29
    - name: Two-season report
      requirements: |
        All readings from both seasons as CSV files, with an account of every gap longer than one hour and its cause.
        Compares each sensor’s drift with its calibration at opening.
      due: 2029-10-19
  acceptance:
    value: required
    rejection_days: 120
    resubmission_days: 90
  time_of_assignment:
    value: on_payment
  third_party_materials: allowed
  fees:
    value: other
    terms: |
      $145 an hour for engineering, $90 an hour for testing and $60 an hour for travel, up to a total of $310,000 for the whole of this SOW.
      $4,150 for each set of instruments fitted and accepted, which covers its parts, its calibration and its share of the mounting hardware.
      The cost of freight and of the boat, at what Provider paid for each, with the receipt.
  currency: USD
  invoicing: On the last business day of each month, for the hours worked and the instruments accepted in that month, with a record of the hours by person and by Deliverable. Freight and the lift are invoiced in the month Provider pays for them.
  payment_days: 45
  customer_obligations: |
    Lend Provider one complete bay, with its data logger and racking, by October 11, 2027, and leave it with Provider until the last Deliverable is accepted.
    Give Provider’s staff access to the Rockland yard on business days, and to a boat with a qualified operator on the days the parties agree.
    Answer a written question about the hull, the power supply or the data logger within three business days.
  insurance_minimums: |
    Each party: commercial general liability, $1,000,000 for each occurrence and $2,000,000 in total.
    Provider: professional liability, $2,000,000 for each claim; workers’ compensation as the law requires.
    Customer: warehouse liability, $5,000,000 for each occurrence, covering Provider’s staff while they are on site.
key_terms:
  governing_law: The laws of the Commonwealth of Massachusetts, U.S.A.
  chosen_courts: The Business Litigation Session of the Superior Court, Suffolk County, and the United States District Court for the District of Massachusetts
  general_cap:
    value: fixed_amount
    amount: 1250000
  increased_claims:
    value: fixed_amount
    claims: |
      A breach of Section 3 (Privacy & Security), including a breach of the DPA or of the Security Policy named below.
      A breach of Section 11 (Confidentiality), other than one that concerns only the existence of this Agreement.
      A party’s failure to carry the insurance that Section 10 (Insurance) requires while the Services are performed at Customer’s premises.
    amount: 5000000
  unlimited_claims: |
    Each party’s obligations under Section 9 (Indemnification).
    Fraud, gross negligence or willful misconduct by either party.
    Customer’s obligation to pay undisputed Fees under Section 4 (Payment & Taxes).
  provider_covered_claims: |
    Any claim that a Deliverable or a Pre-Existing Material, used as this Agreement allows, infringes someone else’s patent, copyright, trademark or trade secret.
    Any claim for injury to a person or damage to a vessel caused by Provider’s staff while they are on site or at the Rockland yard.
  customer_covered_claims: |
    Any claim that Customer Materials, used as this Agreement allows, infringe someone else’s patent, copyright, trademark or trade secret.
    Any claim by a showroom that its paper curled, unless instruments that Provider fitted caused it.
  additional_warranties: |
    Each party will keep current every license and permit it needs to work on navigable waters.
    Each party will train the staff it sends aboard in the use of life jackets and radios.
  customer_policies: |
    Birdorbs Contractor Safety Rules, dated January 4, 2027, attached.
    Birdorbs Warehouse Access Rules, edition 7, at https://birdorbs.example/policies/contractors/warehouse-access-rules-edition-7
  security_policy: Birdorbs Systems Information Security Policy, version 3.2, dated June 1, 2027, attached.
  dpa: Data Processing Agreement between the parties dated September 1, 2027.
  termination_rights: Customer may terminate this Agreement by giving 60 days’ notice if the showrooms withdraw from the program.
~~~
