#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/agreements-kit:0.1.0" as kit

#let d = qm.data
#let steward = d.steward
#let contributor = d.contributor
#let mailbox = regex("^[^\s@]+@[^\s@]+$")
#let nonprofit-promise = regex(" In return, [^.]+\.")

// Wording that stands in the right column with the terms, outside any row.
#let passage(above, body) = block(above: above, below: 0pt, inset: (left: kit.aside + kit.gutter), body)

// A web or email address inside a sentence, linked. One too long for a line may break after its
// marks: the empty box adds no character, so the address copies out as typed.
#let address(field, ..blank) = {
  let body = qm.ink(steward, field)
  if body == none { return kit.value(none, ..blank) }
  let typed = qm.str(steward.at(field))
  let target = if typed.starts-with("https://") { typed } else if typed.contains(mailbox) { "mailto:" + typed }
  context {
    let shown = kit.value(body)
    let long = measure(shown).width > page.width - 2 * kit.margins.x - kit.aside - kit.gutter
    show regex("[@/.?&=_-]"): it => if long { it + box() } else { it }
    if target == none { shown } else { link(target, shown) }
  }
}

#let ids = range(contributor.account_ids.len()).map(i => qm.ink(contributor, "account_ids." + str(i))).filter(id => id not in (none, ""))

// What the contributor filled in, or rules to write on by hand under fields to type in.
#let answer(field, body, label, lines: 1) = kit.value(body, lines: lines, over: (i, width, height) => qm.form-field(
  field + if lines > 1 { "_" + str(i + 1) },
  field: "contributor." + field,
  tooltip: label + if lines > 1 { ", line " + str(i + 1) },
  width: width,
  height: height,
))

#let begun(group) = group.pairs().any(((key, value)) => key != "$path" and value not in ("", none, false, ()))
#let started = d.project != "" or begun(steward) or begun(contributor)
#if started and d.project == "" {
  qm.warn("project", "Name the project. Its blank cannot be typed in on screen, so a contributor would find it empty.")
}
#if started and steward.name == "" {
  qm.warn("steward.name", "Name the steward. Without one the agreement licenses contributions to nobody.")
}
#if started and steward.email == "" {
  qm.warn("steward.email", "Give the address for signed forms. Without one a contributor cannot tell where to send the agreement.")
}
#if steward.email != "" and not qm.str(steward.email).contains(mailbox) {
  qm.warn("steward.email", "Write one email address, such as cla@project.example. As it stands, a contributor cannot send a form to it.")
}
#if steward.privacy_policy != "" and not qm.str(steward.privacy_policy).starts-with("https://") {
  qm.warn("steward.privacy_policy", "Start the address with https://. Without it the address prints but is not a link.")
}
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

// The width turns the title after "Contributor".
#block(width: 370pt, below: 28pt, kit.title[
  Individual Contributor License Agreement #text(font: kit.serif, size: kit.size.body, weight: "regular", tracking: 0pt, fill: kit.muted)[("Agreement")]
])

#passage(0pt)[
  // Room to write on the rules between the lines.
  #set par(leading: 1em, spacing: 1.6em) if "" in (d.project, steward.name, steward.email)
  Thank you for your interest in #kit.value(qm.ink(steward, "name"), width: 190pt) (the "Steward"), manager of #kit.value(qm.ink(d, "project"), width: 120pt). To clarify the intellectual property license granted with Contributions from any person or entity, the Steward must have on file a signed Contributor License Agreement ("CLA") from each Contributor, indicating agreement with the license terms below. This agreement is for your protection as a Contributor as well as the protection of the Steward and its users. It does not change your rights to use your own Contributions for any other purpose.

  Please complete and sign this Agreement, and then email a pdf copy to #address("email", width: 190pt) only (do not copy any other persons or lists). Read this document carefully before signing and keep a copy for your records.
]

#v(16pt, weak: true)

#kit.key-terms(
  kit.term([Full name:], whole: true, {
    answer("name", qm.ink(contributor, "name"), "Full name")
    block(above: 9pt, below: 0pt, kit.options(kit.option(
      contributor.family_name_first,
      qm.region("contributor.family_name_first")[check this box only if you entered names with your family name first],
    )))
  }),
  kit.term(
    [Public name:],
    whole: true,
    note: [your public name might not include honorific, suffix, or middle name],
    answer("public_name", qm.ink(contributor, "public_name"), "Public name"),
  ),
  kit.term([Residence Address:], whole: true, answer("address", qm.ink(contributor, "address"), "Residence address", lines: 2)),
  kit.term([Country:], whole: true, answer("country", qm.ink(contributor, "country"), "Country")),
  kit.term([E-Mail:], whole: true, answer("email", qm.ink(contributor, "email"), "E-Mail")),
  kit.term(
    [(optional) account id(s):],
    whole: true,
    note: [the account you submit work from, and the site it is on],
    answer("account_ids", ids.join[, ], "Account IDs, optional"),
  ),
)

#v(18pt, weak: true)

#{
  let terms = read("assets/terms.md")
  kit.standard-terms(if steward.nonprofit_promise == "included" { terms } else { terms.replace(nonprofit-promise, "") })
}

#let semibold = text.with(weight: "semibold")
#kit.signatures(
  ([],),
  kit.signature-row(semibold[Please sign:], height: 36pt),
  kit.signature-row(semibold[Date:], open: contributor.signed == none, if contributor.signed != none { qm.ink(contributor, "signed", kit.date) } else {
    qm.form-field("signed", field: "contributor.signed", tooltip: "Date signed", width: 200pt, height: 15pt)
  }),
)

#passage(16pt)[
  This is a legal contract containing Personally Identifiable Information.
  #if steward.privacy_policy != "" [
    Please refer to #address("privacy_policy") for the policy governing how this information is used and shared.
  ]
]

#kit.attribution[This agreement is derived from the Individual Contributor License Agreement V2.2 provided by The Apache Software Foundation, and differs from the original.]
