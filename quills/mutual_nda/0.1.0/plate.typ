#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/agreements-kit:0.1.0" as kit

#let d = qm.data
#let terms-url = "https://commonpaper.com/standards/mutual-nda/1.0"
#let licence-url = "https://creativecommons.org/licenses/by/4.0/"

// The years of a fixed term as the parties agreed them, or the form's own "[1 year(s)]": a rule
// to write the number on, or, once the other choice is taken, its printed words.
#let years(field) = {
  let agreed = if d.at(field).value == "fixed_term" { d.at(field).years }
  if agreed == none { kit.value(none, width: 40pt, unit: [year(s)], hint: [[1 year(s)]]) } else {
    kit.value[#qm.ink(d, field + ".years") #if agreed == 1 [year] else [years]]
  }
}
#let choice(field, id, body) = kit.option(d.at(field).value == id, qm.region(field + ".value", body))
#let parties = (d.party_1, d.party_2).map(party => (party, if party.company != "" { "company" } else { "name" }))

#let names = parties.map(((party, key)) => qm.ink(party, key))

#if qm.str(d.governing_law).contains(regex("(?i)\b(laws?|state)\b")) {
  qm.warn("governing_law", "Write the state's name alone, such as Maine. Section 9 already says “the laws of the State of” before it, so these words would read twice.")
}

#show: kit.sheet.with(
  paper: d.paper,
  title: "Mutual Non-Disclosure Agreement",
  author: parties.map(((party, key)) => qm.str(party.at(key))),
  running-title: [Mutual Non-Disclosure Agreement],
  running-note: names.filter(name => name != none).join[ · ],
)

#kit.title(parties: names)[Mutual Non-Disclosure Agreement]

#kit.key-terms(
  kit.term(text(size: kit.size.small, tracking: 0.04em)[USING THIS MUTUAL NON-DISCLOSURE AGREEMENT])[
    This Mutual Non-Disclosure Agreement (the “MNDA”) consists of: (1) this Cover Page (“*Cover Page*”) and (2) the Common Paper Mutual NDA Standard Terms Version 1.0 (“*Standard Terms*”) identical to those posted at #link(terms-url)[commonpaper.com/standards/mutual-nda/1.0]. Any modifications of the Standard Terms should be made on the Cover Page, which will control over conflicts with the Standard Terms.
  ],
  kit.term(
    [Purpose],
    note: [How Confidential Information may be used],
    anchor: <purpose>,
    kit.value(
      qm.ink(d, "purpose"),
      lines: 2,
      hint: [[Evaluating whether to enter into a business relationship with the other party.]],
    ),
  ),
  kit.term(
    [Effective Date],
    anchor: <effective-date>,
    kit.value(qm.ink(d, "effective", kit.date), lines: 1, hint: [[Today’s date]]),
  ),
  kit.term(
    [MNDA Term],
    note: [The length of this MNDA],
    anchor: <mnda-term>,
    kit.options(
      choice("mnda_term", "fixed_term")[Expires #years("mnda_term") from Effective Date.],
      choice("mnda_term", "until_terminated")[Continues until terminated in accordance with the terms of the MNDA.],
    ),
  ),
  kit.term(
    [Term of Confidentiality],
    note: [How long Confidential Information is protected],
    anchor: <term-of-confidentiality>,
    kit.options(
      choice("term_of_confidentiality", "fixed_term")[#years("term_of_confidentiality") from Effective Date, but in the case of trade secrets until Confidential Information is no longer considered a trade secret under applicable laws.],
      choice("term_of_confidentiality", "in_perpetuity")[In perpetuity.],
    ),
  ),
  kit.term([Governing Law & Jurisdiction], anchor: <governing-law>, kit.entries(
    ([Governing Law:], kit.value(qm.ink(d, "governing_law"), lines: 1, hint: [[Fill in state]])),
    ([Jurisdiction:], kit.value(
      qm.ink(d, "jurisdiction"),
      lines: 1,
      hint: [[Fill in city or county and state, i.e. “courts located in New Castle, DE”]],
    )),
  )),
  kit.term(
    [MNDA Modifications],
    note: [List any modifications to the MNDA],
    kit.value(qm.ink(d, "modifications"), lines: 2),
  ),
)

#kit.signatures(
  ([PARTY 1], [PARTY 2]),
  lead: [By signing this Cover Page, each party agrees to enter into this MNDA as of the Effective Date.],
  kit.signature-row([Signature], height: 30pt),
  ..(
    ([Print Name], "name"),
    ([Title], "title"),
    ([Company], "company"),
  ).map(((label, key)) => kit.signature-row(label, qm.ink(d.party_1, key), qm.ink(d.party_2, key))),
  kit.signature-row(
    [Notice Address],
    note: [Use either email or postal address],
    height: 31pt,
    qm.ink(d.party_1, "notice_address"),
    qm.ink(d.party_2, "notice_address"),
  ),
  kit.signature-row([Date], qm.ink(d.party_1, "signed", kit.date), qm.ink(d.party_2, "signed", kit.date)),
)

#kit.attribution[Common Paper Mutual Non-Disclosure Agreement (Version 1.0) free to use under #link(licence-url)[CC BY 4.0].]

#pagebreak()

#kit.standard-terms(
  read("assets/standard-terms.md"),
  anchors: (
    "Purpose": <purpose>,
    "Effective Date": <effective-date>,
    "MNDA Term": <mnda-term>,
    "Term of Confidentiality": <term-of-confidentiality>,
    "Governing Law": <governing-law>,
    "Jurisdiction": <governing-law>,
  ),
)
