#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/agreements-kit:0.1.0" as kit

#let d = qm.data
#let steward = d.steward
#let contributor = d.contributor
// Keeps the title on one line on A4.
#let title-size = 23pt
#let nonprofit-promise = regex(" In return, [^.]+\.")

// Wording that stands in the right column with the terms, outside any row.
#let passage(above, body) = block(above: above, below: 0pt, inset: (left: kit.aside + kit.gutter), body)

// A web or email address inside a sentence, linked. One too long for a line may break after its
// marks: the empty box adds no character, so the address copies out as typed.
#let address(field, ..blank) = {
  let body = qm.ink(steward, field)
  if body == none { return kit.value(none, ..blank) }
  let typed = qm.str(steward.at(field))
  let target = if typed.starts-with("https://") { typed } else if typed.contains(regex("^[^\s@]+@[^\s@]+$")) { "mailto:" + typed }
  context {
    let shown = kit.value(body)
    let long = measure(shown).width > page.width - 2 * kit.margins.x - kit.aside - kit.gutter
    show regex("[@/.?&=_-]"): it => if long { it + box() } else { it }
    if target == none { shown } else { link(target, shown) }
  }
}

#let ids = range(contributor.account_ids.len()).map(i => qm.ink(contributor, "account_ids." + str(i))).filter(id => id not in (none, ""))

#if steward.name != "" and steward.nonprofit_promise == "" {
  qm.warn("steward.nonprofit_promise", "Choose whether the steward makes the nonprofit promise. The agreement prints without it until you do.")
}

#show: kit.sheet.with(
  paper: d.paper,
  title: "Individual Contributor License Agreement",
  author: qm.str(contributor.name),
  running-title: [Individual Contributor License Agreement],
  running-note: if contributor.name != "" { qm.ink(contributor, "name") } else { qm.ink(d, "project") },
)
// The source has straight quotation marks throughout.
#set smartquote(enabled: false)

#kit.title(text(size: title-size)[Individual Contributor License Agreement])

#v(18pt, weak: true)

#grid(
  columns: (kit.aside, 1fr),
  column-gutter: kit.gutter,
  [("Agreement")],
  {
    // Room to write on the rules between the lines.
    set par(leading: 1em, spacing: 1.2em) if "" in (d.project, steward.name, steward.email)
    [Thank you for your interest in #kit.value(qm.ink(d, "project"), width: 120pt), managed by #kit.value(qm.ink(steward, "name"), width: 190pt) (the "Steward"). To clarify the intellectual property license granted with Contributions from any person or entity, the Steward must have on file a signed Contributor License Agreement ("CLA") from each Contributor, indicating agreement with the license terms below. This agreement is for your protection as a Contributor as well as the protection of the Steward and its users. It does not change your rights to use your own Contributions for any other purpose.

    Please complete and sign this Agreement, and then email a pdf copy to #address("email", width: 190pt) only (do not copy any other persons or lists). Read this document carefully before signing and keep a copy for your records.]
  },
)

#v(16pt, weak: true)

#kit.key-terms(
  kit.term([Full name:], whole: true, {
    kit.value(qm.ink(contributor, "name"), lines: 1)
    block(above: 9pt, below: 0pt, kit.options(kit.option(
      contributor.family_name_first,
      qm.region("contributor.family_name_first")[check this box only if you entered names with your family name first],
    )))
  }),
  kit.term(
    [Public name:],
    whole: true,
    note: [your public name might not include honorific, suffix, or middle name],
    kit.value(qm.ink(contributor, "public_name"), lines: 1),
  ),
  kit.term([Residence Address:], whole: true, kit.value(qm.ink(contributor, "address"), lines: 2)),
  kit.term([Country:], whole: true, kit.value(qm.ink(contributor, "country"), lines: 1)),
  kit.term([E-Mail:], whole: true, kit.value(qm.ink(contributor, "email"), lines: 1)),
  kit.term([(optional) account id(s):], whole: true, kit.value(ids.join[, ], lines: 1)),
)

#pagebreak()

#{
  let terms = read("assets/terms.md")
  kit.standard-terms(if steward.nonprofit_promise == "included" { terms } else { terms.replace(nonprofit-promise, "") })
}

#kit.signatures(
  ([],),
  kit.signature-row([Please sign:], height: 30pt),
  kit.signature-row([Date:], qm.ink(contributor, "signed", kit.date)),
)

#passage(16pt)[
  This is a legal contract containing Personally Identifiable Information.
  #if steward.privacy_policy != "" [
    Please refer to #address("privacy_policy") for the policy governing how this information is used and shared.
  ]
]

#kit.attribution[This agreement is derived from the Individual Contributor License Agreement V2.2 provided by The Apache Software Foundation, and differs from the original.]
