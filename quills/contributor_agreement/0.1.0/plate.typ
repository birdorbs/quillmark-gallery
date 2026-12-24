#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/agreements-kit:0.1.0" as kit

#let d = qm.data
// Keeps the title on one line on A4.
#let title-size = 23pt
#let policy-url = "https://s.apache.org/cla-privacy-policy"

// Wording that stands in the right column with the terms, outside any row.
#let passage(above, body) = block(above: above, below: 0pt, inset: (left: kit.aside + kit.gutter), body)

#let ids = range(d.apache_ids.len()).map(i => qm.ink(d, "apache_ids." + str(i))).filter(id => id not in (none, ""))
#for (i, id) in d.apache_ids.enumerate() {
  if id != "" and not qm.str(id).contains(regex("^[A-Za-z][A-Za-z0-9]{2,}$")) {
    qm.warn("apache_ids." + str(i), "An Apache ID starts with a letter and has at least two more letters or digits, with no other characters.")
  }
}

#show: kit.sheet.with(
  paper: d.paper,
  title: "Individual Contributor License Agreement",
  author: qm.str(d.full_name),
  running-title: [Individual Contributor License Agreement],
  running-note: qm.ink(d, "full_name"),
)
// The source has straight quotation marks throughout.
#set smartquote(enabled: false)

#kit.title(text(size: title-size)[Individual Contributor License Agreement])

#v(18pt, weak: true)

#grid(
  columns: (kit.aside, 1fr),
  column-gutter: kit.gutter,
  [("Agreement") V2.2],
  [
    Thank you for your interest in The Apache Software Foundation (the "Foundation"). To clarify the intellectual property license granted with Contributions from any person or entity, the Foundation must have on file a signed Contributor License Agreement ("CLA") from each Contributor, indicating agreement with the license terms below. This agreement is for your protection as a Contributor as well as the protection of the Foundation and its users. It does not change your rights to use your own Contributions for any other purpose.

    Please complete and sign this Agreement, and then email a pdf copy to #link("mailto:secretary@apache.org")[secretary\@apache.org] only (do not copy any other persons or lists). Read this document carefully before signing and keep a copy for your records.
  ],
)

#v(16pt, weak: true)

#kit.key-terms(
  kit.term(
    [Full name:],
    whole: true,
    note: [\* if you do not enter a public name your full name will be public],
    {
      kit.value(qm.ink(d, "full_name"), lines: 1)
      block(above: 9pt, below: 0pt, kit.options(kit.option(
        d.family_name_first,
        qm.region("family_name_first")[check this box only if you entered names with your family name first],
      )))
    },
  ),
  kit.term(
    [\*Public name:],
    whole: true,
    note: [your public name might not include honorific, suffix, or middle name],
    kit.value(qm.ink(d, "public_name"), lines: 1),
  ),
  kit.term([Residence Address:], whole: true, kit.value(qm.ink(d, "address"), lines: 2)),
  kit.term([Country:], whole: true, kit.value(qm.ink(d, "country"), lines: 1)),
  kit.term([\* E-Mail:], whole: true, kit.value(qm.ink(d, "email"), lines: 1)),
  kit.term([\* (optional) preferred Apache id(s):], whole: true, kit.value(ids.join[, ], lines: 1)),
  kit.term([\* (optional) notify project:], whole: true, kit.value(qm.ink(d, "notify_project"), lines: 1)),
)

#passage(9pt)[\* The starred fields above will become part of your public profile.]

#pagebreak()

#kit.standard-terms(read("assets/terms.md"))

#kit.signatures(
  ([],),
  kit.signature-row([Please sign:], height: 30pt),
  kit.signature-row([Date:], qm.ink(d, "signed", kit.date)),
)

#passage(16pt)[
  This is a legal contract containing Personally Identifiable Information. Please refer to #link(policy-url) for the policy governing how this information is used and shared.
]
