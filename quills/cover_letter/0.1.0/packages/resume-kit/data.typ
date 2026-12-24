// What a job-search quill reads from JSON Resume data, whatever it looks like: dates, links,
// the contact items, the order of the sections and what each row says. Nothing here sets type.
// The engine trims text, so a value with nothing in it prints as none through qm.ink.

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
  grade: score => [GPA #score],
  coursework: "Coursework",
  continued: title => [#title (continued)],
  resume: "Resume",
  page: "Page",
  page-count: "1 of 1",
)

#let section-ids = words.titles.keys()
#let term-sections = ("skills", "languages", "interests")

#let papers = (us_letter: "us-letter", a4: "a4")

#let typed(value) = if value == none { "" } else { qm.str(value).trim() }

#let document-title(basics, kind: words.resume) = (typed(basics.name), kind).filter(part => part != "").join(", ")

#let year-month(value) = {
  let parts = typed(value).match(regex("^(\d{4})(?:-(\d{1,2}))?(?:-(\d{1,2}))?$"))
  if parts != none {
    let (year, month, _) = parts.captures
    (year: int(year), month: if month != none { int(month) })
  }
}

#let impossible(read) = read != none and read.month != none and (read.month < 1 or read.month > 12)

#let date(value, words: words) = {
  let read = year-month(value)
  if typed(value) == "" { none } else if read == none or impossible(read) { typed(value) } else if read.month == none {
    str(read.year)
  } else {
    words.months.at(read.month - 1) + nbsp + str(read.year)
  }
}

#let date-warnings(row, start, end) = {
  let path = row.at("$path")
  let (from, to) = (start, end).map(key => year-month(row.at(key)))
  for (key, read) in ((start, from), (end, to)).dedup() {
    if impossible(read) {
      qm.warn(path + key, typed(row.at(key)) + " names no month, so it prints as typed. Write a month as YYYY-MM, such as 2023-06.")
    }
  }
  if from != none and to != none and not impossible(from) and not impossible(to) {
    let backwards = to.year < from.year or (
      to.year == from.year and to.month != none and from.month != none and to.month < from.month
    )
    if backwards { qm.warn(path + end, "This ends before it starts. Check both dates.") }
  }
}

#let date-range(row, start: "start_date", end: "end_date", words: words) = {
  let from = date(row.at(start), words: words)
  let to = date(row.at(end), words: words)
  let path = row.at("$path")
  if from == none and to == none { return none }
  if from == none or from == to {
    qm.region(path + end, to)
  } else {
    qm.region(path + start, from)
    [#nbsp–#nbsp]
    qm.region(path + end, if to == none { words.present } else { to })
  }
  date-warnings(row, start, end)
}

#let scheme = regex("^([A-Za-z][A-Za-z0-9+.-]*://|mailto:|tel:)")

#let href(value) = if typed(value).contains(scheme) { typed(value) } else { "https://" + typed(value) }

#let display-url(value) = typed(value).replace(scheme, "").trim("www.", at: start, repeat: false).trim("/", at: end)

#let linked(body, url) = if typed(url) == "" or body == none { body } else { link(href(url), body) }

#let printed-url(owner, key: "url") = if typed(owner.at(key)) != "" {
  link(href(owner.at(key)), qm.region(owner.at("$path") + key, display-url(owner.at(key))))
}

// The first number in a phone field, without the extension or the note after it, or none where it
// has too few or too many digits to be one number.
#let dialled(phone) = {
  let number = typed(phone).trim(regex("[^0-9+(]+"), at: start).split(regex("[\p{L},;#]| / ")).first()
  let abroad = number.contains(regex("^\(?(\+|00)"))
  let digits = (if abroad { number.replace("(0)", "") } else { number }).replace(regex("[^0-9]"), "")
  if digits.len() >= 7 and digits.len() <= 15 { if number.contains("+") { "+" } + digits }
}

#let place(location) = {
  let parts = (
    qm.ink(location, "city"),
    if location.region != "" { qm.ink(location, "region") } else { qm.ink(location, "country_code") },
  ).filter(part => part != none)
  if parts.len() > 0 { parts.join(", ") }
}

#let contact(basics, profiles: true) = {
  let items = ()
  if basics.email != "" {
    items.push(link("mailto:" + typed(basics.email), qm.ink(basics, "email")))
  }
  if basics.phone != "" {
    let number = dialled(basics.phone)
    let printed = qm.ink(basics, "phone")
    items.push(if number != none { link("tel:" + number, printed) } else { printed })
  }
  items.push(place(basics.location))
  items.push(printed-url(basics))
  for profile in if profiles { basics.profiles } else { () } {
    items.push(if profile.url != "" { printed-url(profile) } else if profile.username != "" {
      if profile.network != "" [#qm.ink(profile, "network"): ]
      qm.ink(profile, "username")
    })
  }
  items.filter(item => item != none)
}

#let joined(parts) = {
  let parts = parts.filter(part => part != none)
  if parts.len() > 0 { parts.join(", ") }
}

#let degree(row, words) = {
  let (kind, area) = (qm.ink(row, "study_type"), qm.ink(row, "area"))
  if kind == none or area == none {
    kind
    area
  } else if lower(typed(row.area)).starts-with("in ") [#kind #area] else { (words.degree)(kind, area) }
}

#let grade(row, words) = {
  let score = qm.ink(row, "score")
  let bare = typed(row.score).match(regex("^(\d{1,2})([.,]\d+)?(\s*/\s*\d+([.,]\d+)?)?$"))
  if bare != none and int(bare.captures.first()) <= 10 { (words.grade)(score) } else { score }
}

#let readers = (
  work: (row, words) => (
    title: qm.ink(row, "name"),
    note: qm.ink(row, "description"),
    place: qm.ink(row, "location"),
    role: qm.ink(row, "position"),
    dates: date-range(row, words: words),
    summary: qm.ink(row, "summary"),
    points: qm.ink(row, "highlights"),
  ),
  volunteer: (row, words) => (
    title: qm.ink(row, "organization"),
    role: qm.ink(row, "position"),
    dates: date-range(row, words: words),
    summary: qm.ink(row, "summary"),
    points: qm.ink(row, "highlights"),
  ),
  education: (row, words) => (
    title: qm.ink(row, "institution"),
    role: degree(row, words),
    detail: grade(row, words),
    dates: date-range(row, words: words),
    tail: {
      let courses = joined(qm.ink(row, "courses"))
      if courses != none [#words.coursework: #courses]
    },
  ),
  projects: (row, words) => (
    title: qm.ink(row, "name"),
    note: qm.ink(row, "entity"),
    site: printed-url(row),
    role: joined(qm.ink(row, "roles")),
    dates: date-range(row, words: words),
    summary: qm.ink(row, "description"),
    points: qm.ink(row, "highlights"),
    tail: joined(qm.ink(row, "keywords")),
  ),
  certificates: (row, words) => (
    title: qm.ink(row, "name"),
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
    title: qm.ink(row, "name"),
    note: qm.ink(row, "publisher"),
    dates: date-range(row, start: "release_date", end: "release_date", words: words),
    summary: qm.ink(row, "summary"),
  ),
  references: (row, words) => (
    title: qm.ink(row, "name"),
    summary: qm.ink(row, "reference"),
  ),
)

#let blank-parts = (
  title: none,
  note: none,
  place: none,
  site: none,
  role: none,
  detail: none,
  dates: none,
  summary: none,
  points: (),
  tail: none,
)

#let employer-key = (work: "name", volunteer: "organization")

// The rows as arrays of successive ones at one organization. Two places part a run and a blank one
// does not. A row with no role starts its own, having nothing to print under the organization.
#let runs(id, rows) = {
  let runs = ()
  let (name, place) = ("", "")
  for item in rows {
    let named = lower(typed(item.row.at(employer-key.at(id, default: ""), default: "")))
    let placed = lower(typed(item.row.at("location", default: "")))
    if named != "" and named == name and (placed == place or placed == "" or place == "") and item.parts.role != none {
      runs.last().push(item)
      if place == "" { place = placed }
    } else {
      runs.push((item,))
      (name, place) = (named, placed)
    }
  }
  runs
}

#let shared-once = (
  description: "This organization prints once over its successive roles, with the first description given. Yours here is not printed.",
  url: "This organization prints once over its successive roles, linked to the first website given. Yours here is not used.",
)

#let entries(id, rows, words: words) = {
  let read = readers.at(id)
  let printed = rows
    .map(row => {
      let parts = blank-parts + read(row, words)
      (row: row, parts: parts + (points: parts.points.filter(point => point != none)))
    })
    .filter(item => item.parts.values().any(part => part not in (none, ())))

  ()
  for run in runs(id, printed) {
    let first(key) = run.map(item => item.row.at(key, default: "")).find(value => typed(value) != "")
    let part(key) = run.map(item => item.parts.at(key)).find(value => value != none)
    for (i, item) in run.enumerate() {
      let unused = for (key, message) in shared-once {
        let value = typed(item.row.at(key, default: ""))
        if i > 0 and value != "" and value != typed(first(key)) { qm.warn(item.row.at("$path") + key, message) }
      }
      ((
        ..item.parts,
        title: linked(item.parts.title, first("url")),
        note: part("note"),
        place: part("place"),
        role: if unused == none { item.parts.role } else { item.parts.role + unused },
        section: id,
        continues: i > 0,
      ),)
    }
  }
}

#let terms(id, rows) = {
  let read(row) = if id == "languages" {
    (label: qm.ink(row, "language"), qualifier: qm.ink(row, "fluency"), detail: none)
  } else {
    (
      label: qm.ink(row, "name"),
      qualifier: if id == "skills" { qm.ink(row, "level") },
      detail: joined(qm.ink(row, "keywords")),
    )
  }
  rows.map(read).filter(term => term.values().any(part => part != none))
}

#let sections(d) = {
  let chosen = d.section_order.filter(id => id in section-ids).dedup()
  (chosen + section-ids.filter(id => id not in chosen)).filter(id => {
    (if id in term-sections { terms(id, d.at(id)) } else { entries(id, d.at(id)) }).len() > 0
  })
}

#let section-title(d, id, words: words) = {
  let chosen = d.section_order.position(choice => choice == id)
  qm.region(if chosen == none { id } else { "section_order." + str(chosen) }, words.titles.at(id))
}
