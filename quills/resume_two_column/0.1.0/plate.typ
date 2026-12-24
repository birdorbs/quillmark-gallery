#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/resume-kit:0.1.0" as kit
#import "@local/columns-kit:0.1.0" as look

#let d = qm.data

#show: look.sheet.with(
  paper: d.paper,
  title: kit.document-title(d.basics),
  author: qm.str(d.basics.name),
  name: qm.ink(d, "basics.name"),
)

#let printed(ids, narrow: false) = for id in ids {
  look.section(kit.section-title(d, id), narrow: narrow)
  qm.region(id, if id in kit.term-sections {
    look.term-list(kit.terms(id, d.at(id)))
  } else {
    look.entry-list(kit.entries(id, d.at(id)), narrow: narrow)
  })
}

#let (main, side) = look.split(kit.sections(d))

#look.header(d.basics, summary: qm.ink(d, "basics.summary"))
#look.pair(printed(main), printed(side, narrow: true), hang: look.hang)
