#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/agreements-kit:0.1.0" as kit

#let d = qm.data

#show: kit.sheet.with(title: "Kit check", author: qm.str(d.customer), running-title: [Kit check])

#kit.title[Kit check]

#kit.key-terms(
  kit.term([Customer], anchor: <customer>, kit.value(qm.ink(d, "customer"), lines: 1)),
  kit.term([Provider], anchor: <provider>, kit.value(qm.ink(d, "provider"), lines: 1)),
  kit.term([Effective Date], anchor: <effective-date>, kit.value(qm.ink(d, "effective", kit.date), lines: 1)),
  kit.term([General Cap Amount], anchor: <general-cap>, kit.value(qm.ink(d, "cap"), lines: 1)),
  kit.term([Fees], anchor: <fees>, kit.options(
    kit.option(true)[Hourly, as each SOW states.],
    kit.option(false)[Fixed at #kit.value(qm.ink(d, "rate")).],
    kit.option(false)[Monthly, at #kit.value(none, unit: [a month], hint: [[amount] a month]).],
  )),
)

#kit.signatures(
  ([CUSTOMER], [PROVIDER]),
  kit.signature-row([Signature], height: 30pt),
  kit.signature-row([Company], qm.ink(d, "customer"), qm.ink(d, "provider")),
)

#pagebreak()

#let elsewhere = (
  "Additional Warranties", "Chosen Courts", "Customer Covered Claim", "Customer Covered Claims",
  "Customer Obligations", "Customer Policies", "Deliverable", "Deliverables", "DPA", "Governing Law",
  "Increased Cap Amount", "Increased Claims", "Insurance Minimums", "Payment Period",
  "Provider Covered Claim", "Provider Covered Claims", "Rejection Period", "Resubmission Period",
  "Security Policy", "SOW Term", "Time of Assignment", "Unlimited Claims",
)

#kit.standard-terms(
  read("assets/terms.md"),
  anchors: (
    "Customer": <customer>,
    "Provider": <provider>,
    "Effective Date": <effective-date>,
    "General Cap Amount": <general-cap>,
    "Fees": <fees>,
    ..elsewhere.map(term => (term, none)).to-dict(),
  ),
)
