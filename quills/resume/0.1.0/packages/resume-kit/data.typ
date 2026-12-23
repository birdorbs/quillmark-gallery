// What a job-search quill reads from JSON Resume data, whatever it looks like: dates, links,
// the contact items, the order of the sections and what each row says. Nothing here sets type.

#import "@local/quillmark-helper:0.2.0" as qm

#let nbsp = "\u{00A0}"

#let words = (
  present: "Present",
  months: ("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"),
  titles: (
    work: "Experience",
    education: "Education",
    skills: "Skills",
    projects: "Projects",
    certificates: "Certifications",
    awards: "Awards",
    publications: "Publications",
    volunteer: "Volunteering",
    languages: "Languages",
    interests: "Interests",
    references: "References",
  ),
  degree: (kind, area) => [#kind in #area],
  coursework: "Coursework",
  resume: "Resume",
  page: "Page",
  page-count: "1 of 1",
)

#let section-ids = words.titles.keys()
#let term-sections = ("skills", "languages", "interests")

#let sections(d) = {
  let chosen = d.section_order.filter(id => id in section-ids).dedup()
  (chosen + section-ids.filter(id => id not in chosen)).filter(id => d.at(id).len() > 0)
}

#let typed(value) = if value == none { "" } else { qm.str(value).trim() }

#let date(value, words: words) = {
  let typed = typed(value)
  if typed == "" { return none }
  let parts = typed.match(regex("^(\d{4})(?:-(\d{1,2}))?(?:-(\d{1,2}))?$"))
  if parts == none { return typed }
  let (year, month, _) = parts.captures
  if month == none { return year }
  if int(month) < 1 or int(month) > 12 { return typed }
  words.months.at(int(month) - 1) + nbsp + year
}

#let date-range(row, start: "start_date", end: "end_date", words: words) = {
  let from = date(row.at(start), words: words)
  let to = date(row.at(end), words: words)
  let path = row.at("$path")
  if from == none and to == none { return none }
  if from == none or from == to { return qm.region(path + end, to) }
  qm.region(path + start, from)
  [#nbsp–#nbsp]
  qm.region(path + end, if to == none { words.present } else { to })
}

#let href(value) = {
  let typed = typed(value)
  if typed.contains(regex("^[A-Za-z][A-Za-z0-9+.-]*:")) { typed } else { "https://" + typed }
}

#let display-url(value) = typed(value).replace(regex("^([A-Za-z][A-Za-z0-9+.-]*://(www\.)?|mailto:|tel:)"), "").trim("/", at: end)

#let linked(body, url) = if typed(url) == "" or body == none { body } else { link(href(url), body) }

#let printed-url(owner, key: "url") = if typed(owner.at(key)) != "" {
  link(href(owner.at(key)), qm.region(owner.at("$path") + key, display-url(owner.at(key))))
}

#let place(location) = {
  let parts = (
    qm.ink(location, "city"),
    if location.region != "" { qm.ink(location, "region") } else { qm.ink(location, "country_code") },
  ).filter(part => part != none)
  if parts.len() > 0 { parts.join(", ") }
}

#let contact(basics) = {
  let items = ()
  if basics.email != "" {
    items.push(link("mailto:" + typed(basics.email), qm.ink(basics, "email")))
  }
  if basics.phone != "" {
    let digits = typed(basics.phone).replace(regex("[^0-9+]"), "")
    items.push(if digits.len() >= 7 { link("tel:" + digits, qm.ink(basics, "phone")) } else { qm.ink(basics, "phone") })
  }
  items.push(place(basics.location))
  items.push(printed-url(basics))
  for profile in basics.profiles {
    items.push(if profile.url != "" { printed-url(profile) } else if profile.username != "" {
      if profile.network != "" [#qm.ink(profile, "network"): ]
      qm.ink(profile, "username")
    })
  }
  items.filter(item => item != none)
}

#let joined(parts, separator: ", ") = if parts.len() > 0 { parts.join(separator) }

#let degree(row, words) = if row.study_type != "" and row.area != "" {
  (words.degree)(qm.ink(row, "study_type"), qm.ink(row, "area"))
} else {
  qm.ink(row, "study_type")
  qm.ink(row, "area")
}

#let readers = (
  work: (row, words) => (
    title: linked(qm.ink(row, "name"), row.url),
    note: qm.ink(row, "description"),
    place: qm.ink(row, "location"),
    role: qm.ink(row, "position"),
    dates: date-range(row, words: words),
    summary: qm.ink(row, "summary"),
    points: qm.ink(row, "highlights"),
  ),
  volunteer: (row, words) => (
    title: linked(qm.ink(row, "organization"), row.url),
    role: qm.ink(row, "position"),
    dates: date-range(row, words: words),
    summary: qm.ink(row, "summary"),
    points: qm.ink(row, "highlights"),
  ),
  education: (row, words) => (
    title: linked(qm.ink(row, "institution"), row.url),
    role: degree(row, words),
    detail: qm.ink(row, "score"),
    dates: date-range(row, words: words),
    tail: if row.courses.len() > 0 [#words.coursework: #joined(qm.ink(row, "courses"))],
  ),
  projects: (row, words) => (
    title: linked(qm.ink(row, "name"), row.url),
    note: qm.ink(row, "entity"),
    place: printed-url(row),
    role: joined(qm.ink(row, "roles")),
    dates: date-range(row, words: words),
    summary: qm.ink(row, "description"),
    points: qm.ink(row, "highlights"),
    tail: joined(qm.ink(row, "keywords")),
  ),
  certificates: (row, words) => (
    title: linked(qm.ink(row, "name"), row.url),
    note: qm.ink(row, "issuer"),
    dates: date-range(row, start: "date", end: "date", words: words),
  ),
  awards: (row, words) => (
    title: qm.ink(row, "title"),
    note: qm.ink(row, "awarder"),
    dates: date-range(row, start: "date", end: "date", words: words),
    summary: qm.ink(row, "summary"),
  ),
  publications: (row, words) => (
    title: linked(qm.ink(row, "name"), row.url),
    note: emph(qm.ink(row, "publisher")),
    dates: date-range(row, start: "release_date", end: "release_date", words: words),
    summary: qm.ink(row, "summary"),
  ),
  references: (row, words) => (
    title: qm.ink(row, "name"),
    summary: qm.ink(row, "reference"),
  ),
)

#let blank-entry = (
  title: none,
  note: none,
  place: none,
  role: none,
  detail: none,
  dates: none,
  summary: none,
  points: (),
  tail: none,
  continues: false,
  grouped: false,
)

#let organisation(id, row) = if id == "work" {
  (typed(row.name), typed(row.location))
} else if id == "volunteer" {
  (typed(row.organization),)
}

#let entries(id, rows, words: words) = {
  let read = readers.at(id)
  let names = rows.map(row => organisation(id, row))
  let same(i, j) = j >= 0 and j < rows.len() and names.at(i) != none and names.at(i).first() != "" and names.at(i) == names.at(j)
  for (i, row) in rows.enumerate() {
    ((blank-entry + read(row, words) + (continues: same(i, i - 1), grouped: same(i, i - 1) or same(i, i + 1))),)
  }
}

#let terms(id, rows) = rows.map(row => if id == "languages" {
  (label: qm.ink(row, "language"), qualifier: qm.ink(row, "fluency"), detail: none)
} else {
  (
    label: qm.ink(row, "name"),
    qualifier: if id == "skills" { qm.ink(row, "level") },
    detail: joined(qm.ink(row, "keywords")),
  )
})
