#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/resume-kit:0.1.0" as kit

#let d = qm.data
#let name = qm.str(d.basics.name)

#show: kit.sheet.with(
  paper: d.paper,
  title: if name != "" { name + ", " + kit.words.resume } else { kit.words.resume },
  author: name,
  name: qm.ink(d, "basics.name"),
)

#kit.header(d.basics)
#kit.summary(qm.ink(d, "basics.summary"))

#for id in kit.sections(d) {
  let chosen = d.section_order.position(choice => choice == id)
  kit.section(qm.region(if chosen == none { id } else { "section_order." + str(chosen) }, kit.words.titles.at(id)))
  qm.region(id, if id in kit.term-sections {
    kit.term-list(kit.terms(id, d.at(id)))
  } else {
    kit.entries(id, d.at(id)).map(kit.entry).join()
  })
}
