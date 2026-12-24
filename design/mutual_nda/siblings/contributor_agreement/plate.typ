#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/agreements-kit:0.1.0" as kit

#let d = qm.data

#show: kit.sheet.with(title: "Kit check", author: qm.str(d.full_name), running-title: [Kit check])

#kit.title[Kit check]

#kit.key-terms(
  kit.term([Full name], kit.value(qm.ink(d, "full_name"), lines: 1)),
)

#kit.signatures(
  ([CONTRIBUTOR],),
  kit.signature-row([Signature], height: 30pt),
  kit.signature-row([Date], qm.ink(d, "signed", kit.date)),
)

#kit.standard-terms("# Terms\n\n" + read("assets/terms.md"))
