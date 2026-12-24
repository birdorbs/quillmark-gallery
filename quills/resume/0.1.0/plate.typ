#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/resume-kit:0.1.0" as kit

#let d = qm.data

#show: kit.sheet.with(
  paper: d.paper,
  title: kit.document-title(d.basics),
  author: qm.str(d.basics.name),
  name: qm.ink(d, "basics.name"),
)

#kit.header(d.basics)
#kit.summary(qm.ink(d, "basics.summary"))

#for id in kit.sections(d) {
  kit.section(kit.section-title(d, id))
  qm.region(id, if id in kit.term-sections {
    kit.term-list(kit.terms(id, d.at(id)))
  } else {
    kit.entry-list(kit.entries(id, d.at(id)))
  })
}
