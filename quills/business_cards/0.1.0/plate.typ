#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/cards-kit:0.1.0" as cards
#import "vcard.typ"
#import "letters.typ": sans-letters, serif-letters

#let d = qm.data
#let org = d.organization

// Palette: black for every word and mark, one accent for the short rule alone.
#let black = rgb("#1b1b1d")
#let inks = (
  teal: rgb("#1d5c63"),
  indigo: rgb("#2a3170"),
  forest: rgb("#1d4d3c"),
  oxblood: rgb("#6e1f30"),
  graphite: rgb("#2b2b30"),
)
#let accent = inks.at(d.accent, default: inks.teal)

// Typefaces and the type scale. Lines have no height of their own: every distance below is
// from one baseline to the next.
#let serif = "IBM Plex Serif"
#let sans = "IBM Plex Sans"
#let condensed = 75%
#let small = 8pt
#let step = 9.6pt
#let name-size = 12.5pt
#let name-step = 14.4pt
#let name-shrunk = 12pt
#let name-floor = 9.5pt
#let spaced = 0.09em
#let monogram-size = 28pt

// Space, baseline to baseline: the organisation to the name, the name to the title, the rule
// to the first contact line, and the least air between the title and the rule.
#let after-organization = 24pt
#let after-name = 12pt
#let after-rule = 10.8pt
#let least-air = 7.2pt
#let after-monogram = 12pt

// The card and its parts
#let sizes = (
  north_america: (width: 3.5in, height: 2in, bleed: 0.125in),
  europe: (width: 85mm, height: 55mm, bleed: 3mm),
)
#let card = sizes.at(d.size, default: sizes.north_america)
#let clear = 5mm
#let measure-width = card.width - 2 * clear
#let room = card.height - 2 * clear
#let logo-height = 8mm
#let logo-width = 25mm
#let logo-gap = 3mm
#let wordmark-height = 7mm
#let wordmark-width = 45mm
#let wordmark-ratio = 2.5
#let back-logo-height = 18mm
#let back-logo-width = 50mm
#let rule-length = 12mm
#let rule-weight = 1pt
#let code-side = 96pt
#let code-gap = 4mm
#let least-module = 0.34mm
#let papers = (print_shop: none, letter_sheet: "us_letter", a4_sheet: "a4")
#let paper = papers.at(d.print_on, default: none)

#let words(field) = qm.str(field).trim()
#let lines-of(field) = qm.str(field).split("\n").map(line => line.trim()).filter(line => line != "")

#set document(
  title: if words(org.name) != "" { words(org.name) + " business cards" } else { "Business cards" },
  author: words(org.name),
)
#set text(
  font: sans,
  stretch: condensed,
  size: small,
  fill: black,
  lang: "en",
  hyphenate: false,
  top-edge: "baseline",
  bottom-edge: "baseline",
)
#set par(leading: step, spacing: step, linebreaks: "optimized", justify: false)
#set block(spacing: 0pt)
#show heading: it => block(it.body)

// Warnings for the person filling the form

#let check-letters(value, field, letters: sans-letters) = {
  let left-over = qm.str(value).normalize(form: "nfc").replace(letters, "").replace(regex("\s"), "")
  if left-over != "" {
    let missing = left-over.clusters().dedup().join(" ")
    qm.warn(field, "The card's typeface has no " + missing + ", so they print as boxes or in another face. Write this in Latin letters.")
  }
}

#for key in ("name", "website", "phone", "address") {
  check-letters(org.at(key), "organization." + key)
}
#for row in d.people {
  check-letters(row.name, cards.cell-path(row, "name"), letters: serif-letters)
  for key in ("job_title", "pronouns", "email", "phone") {
    check-letters(row.at(key), cards.cell-path(row, key))
  }
  if words(row.name) == "" {
    qm.warn(cards.cell-path(row, "name"), "This row has no name, so its cards could be anyone's. Write the name or remove the row.")
  }
}

// The front

// Two parts of a line joined by a middle dot, held to both by no-break spaces.
#let separated(left, right) = [#left#h(0.2em)~·~#h(0.2em)#right]

// A logo `wordmark-ratio` times as wide as it is tall, or wider, is a wordmark: it already says
// the name.
#let is-wordmark() = if org.logo != none {
  let sample = qm.image(org, "logo", decorative: true, height: 10pt)
  sample != none and measure(sample).width >= wordmark-ratio * 10pt
} else { false }

#let logo(height: logo-height, width: logo-width) = if org.logo != none {
  let tall = qm.image(org, "logo", decorative: words(org.name) != "", height: height)
  if tall != none and measure(tall).width > width {
    qm.image(org, "logo", decorative: words(org.name) != "", width: width)
  } else { tall }
}

#let line-count(body, width, leading: step) = {
  calc.round(measure(block(width: width, { set par(leading: leading); body })).height / leading) + 1
}

// A name breaks only at its spaces, never at a hyphen inside a word: each word is a box as wide
// as the word, which cannot wrap inside itself.
#let whole-words(body) = {
  show regex("\S+"): it => context box(width: measure(it).width, it)
  body
}
#let name-text(body, size) = whole-words(text(font: serif, weight: "medium", size: size, body))

// The widest word of `name` set by `setting`.
#let widest-word(name, setting) = {
  qm.str(name).split(regex("\s+")).map(word => measure(setting(word)).width).fold(0pt, calc.max)
}

// The narrowest width at which `body` still takes as many lines as at `width`, so that a
// heading of two lines breaks into two of about the same length; never narrower than `least`,
// its widest unbreakable part.
#let balanced(body, width, leading: step, least: 0pt) = {
  let lines = line-count(body, width, leading: leading)
  if lines < 2 { return width }
  let (low, high) = (calc.max(width / lines, least), width)
  for _ in range(10) {
    let middle = (low + high) / 2
    if line-count(body, middle, leading: leading) > lines { low = middle } else { high = middle }
  }
  high
}

#let named(body, size) = heading(level: 1, bookmarked: paper == none, outlined: false, name-text(body, size))

// The ways to set a name, best first: one line, shrinking half a point at most; two lines; one
// line shrinking to the floor. So a team's names print at 12.5 or 12 pt, one line or two, and
// smaller only where two lines do not fit. Each is (size, lines).
#let name-settings(name, width) = {
  let found = ()
  let fits(size) = measure(name-text(name, size)).width <= width
  let size = name-size
  while size >= name-shrunk {
    if fits(size) {
      found.push((size, 1))
      break
    }
    size -= 0.5pt
  }
  let wrapped = line-count(name-text(name, name-size), width, leading: name-step)
  if wrapped == 2 and widest-word(name, word => name-text(word, name-size)) <= width { found.push((name-size, 2)) }
  let size = name-shrunk - 0.5pt
  while size >= name-floor {
    if fits(size) {
      found.push((size, 1))
      break
    }
    size -= 0.5pt
  }
  found
}

#let front(row) = context {
  let person = row != none
  let wordmark = is-wordmark()
  let mark = if wordmark { logo(height: wordmark-height, width: wordmark-width) } else { logo() }
  let mark-width = if mark != none and not wordmark { measure(mark).width + logo-gap } else { 0pt }
  let org-cap = measure(text(weight: "semibold", top-edge: "cap-height", "H")).height
  let name-ascent = measure(text(font: serif, weight: "medium", size: name-size, top-edge: "ascender", "Hl")).height
  let name-cap(size) = measure(text(font: serif, weight: "medium", size: size, top-edge: "cap-height", "H")).height

  // The organisation, in tracked capitals beside the logo. A wordmark takes its place, and on
  // the organisation's own card its name takes the person's.
  let heading-line = if person and org.name != "" and not wordmark {
    text(weight: "semibold", tracking: spaced, upper(qm.ink(d, "organization.name")))
  }
  let heading-width = measure-width - mark-width
  let heading-lines = if heading-line != none { line-count(heading-line, heading-width) } else { 1 }
  if heading-lines > 2 {
    qm.warn("organization.name", "The organisation's name takes " + str(heading-lines) + " lines beside its logo. Shorten it, or leave it blank where the logo says it.")
  }

  let name = if person { cards.cell(row, "name") } else if not wordmark { qm.ink(d, "organization.name") }
  let name-field = if person { cards.cell-path(row, "name") } else { "organization.name" }
  let title = if person { cards.cell(row, "job_title") }
  let pronouns = if person { cards.cell(row, "pronouns") }

  // The contact lines, from the foot up.
  let phone = if person { cards.cell(row, "phone") }
  if phone == none { phone = qm.ink(d, "organization.phone") }
  let website = qm.ink(d, "organization.website")
  let email = if person { cards.cell(row, "email") }
  let contacts = ()
  if email != none {
    let wide = measure(email).width
    if wide > measure-width {
      qm.warn(cards.cell-path(row, "email"), "This address is too long for one line of the card, so it prints smaller than the 8 pt a print shop asks for. Shorten it if you can.")
      contacts.push(text(size: small * (measure-width / wide), email))
    } else { contacts.push(email) }
  }
  if phone != none and website != none and measure(separated(phone, website)).width <= measure-width {
    contacts.push(separated(phone, website))
  } else {
    if phone != none { contacts.push(phone) }
    if website != none { contacts.push(website) }
  }
  let address = lines-of(org.address)
  if address.len() > 0 {
    let joined = address.join(", ")
    let shown = if measure(joined).width <= measure-width { (joined,) } else { address }
    contacts += shown.map(line => qm.region("organization.address", line))
  }
  let contact-lines = contacts.map(line => line-count(line, measure-width)).sum(default: 0)
  // The rule rides over the contact lines; with none, where it would stand over three.
  let rule-at = room - ((if contact-lines > 0 { contact-lines } else { 3 }) - 1) * step - after-rule

  // The name and the title, set the first way that leaves air above the rule. With no line of
  // the organisation above it (on the organisation's own card, or with no name and no wordmark)
  // the name takes the top line, beside the logo as the organisation's capitals would.
  let on-top = heading-line == none and not wordmark
  let name-width = if on-top { heading-width } else { measure-width }
  let name-at = org-cap + (heading-lines - 1) * step + after-organization
  if on-top { name-at = name-cap(name-size) } else if wordmark {
    name-at = measure(mark).height + after-organization
  } else if mark != none {
    name-at = calc.max(name-at, measure(mark).height + name-ascent + 2.4pt)
  }
  let title-block(width) = if title != none {
    let title = text(weight: "medium", title)
    let joined = if pronouns != none { separated(title, pronouns) }
    if joined != none and line-count(joined, width) == line-count(title, width) { (joined,) } else {
      (title,) + if pronouns != none { (pronouns,) } else { () }
    }
  } else if pronouns != none { (pronouns,) } else { () }
  let titles = title-block(name-width)
  let title-lines = titles.map(line => line-count(line, name-width)).sum(default: 0)
  if title != none and line-count(text(weight: "medium", title), name-width) > 2 {
    qm.warn(cards.cell-path(row, "job_title"), "This title takes more than two lines. Shorten it.")
  }
  let settings = if name != none { name-settings(name, name-width) } else { () }
  let ends(setting) = {
    let (size, lines) = setting
    name-at + (lines - 1) * name-step + if title-lines > 0 { after-name + (title-lines - 1) * step } else { 0pt }
  }
  let setting = settings.find(setting => ends(setting) + least-air <= rule-at)
  if name != none and setting == none {
    setting = settings.at(0, default: (name-floor, 2))
    if settings.len() == 0 {
      qm.warn(name-field, "This name is too long for the card, even on two lines. Shorten it.")
    } else {
      qm.warn(name-field, "This card holds more than fits: shorten the name, the job title or the organisation's address.")
    }
  }

  if mark != none { place(top + if wordmark { left } else { right }, mark) }
  if heading-line != none {
    place(top + left, dy: org-cap, block(width: balanced(heading-line, heading-width), heading-line))
  }
  if name != none {
    let (size, lines) = setting
    if on-top { name-at = name-cap(size) }
    let width = balanced(name-text(name, size), name-width, leading: name-step, least: widest-word(name, word => name-text(word, size)))
    place(top + left, dy: name-at, block(width: width, { set par(leading: name-step); named(name, size) }))
    if titles.len() > 0 {
      let below = name-at + (lines - 1) * name-step + after-name
      let width = balanced(titles.first(), name-width)
      place(top + left, dy: below, block(width: width, titles.join(linebreak())))
    }
  }
  if name != none or contacts.len() > 0 {
    place(top + left, dy: rule-at, qm.region("accent", line(length: rule-length, stroke: rule-weight + accent)))
  }
  if contacts.len() > 0 {
    place(bottom + left, block(width: measure-width, contacts.join(linebreak())))
  }
}

// The back

// The monogram: the first letter of each word of the organisation's name, but the small words
// and a closing word that says what kind of firm it is ("Saltmarsh & Reed Architects" is SR);
// at most three.
#let initials(name) = {
  let small-words = ("and", "of", "the", "for", "&", "+")
  let kinds = (
    "architects", "associates", "co", "co.", "company", "corp", "corp.", "engineers", "gmbh", "group",
    "inc", "inc.", "llc", "llp", "ltd", "ltd.", "limited", "partners", "plc", "studio", "studios",
  )
  let parts = words(name).split(regex("\s+")).filter(word => word != "")
  while parts.len() > 1 and lower(parts.last().trim(",")) in kinds { parts = parts.slice(0, -1) }
  let letters = (
    parts.join(" ").split(regex("[\s-]+")).filter(word => word != "" and lower(word) not in small-words)
  ).map(word => upper(word.clusters().first()))
  letters.slice(0, calc.min(letters.len(), 3)).join()
}

// What a contact code holds for `row` (the organisation's for `none`), as the arguments of
// `vcard.vcard`.
#let contact-of(row) = {
  let field(key) = if row != none { words(row.at(key)) } else { "" }
  (
    name: field("name"),
    family: field("family_name"),
    organization: words(org.name),
    title: field("job_title"),
    phone: if field("phone") != "" { field("phone") } else { words(org.phone) },
    email: field("email"),
    website: words(org.website),
    address: lines-of(org.address),
  )
}

// Whether a code for `row` would say anything: a name, or a way to reach someone.
#let says-anything(row) = {
  let of = contact-of(row)
  ("name", "organization", "phone", "email", "website").any(key => of.at(key) != "") or of.address.len() > 0
}

// The code, and the white its four quiet modules add round it, or `none`.
#let contact-code(row) = {
  if not says-anything(row) { return none }
  let card(leave-out) = vcard.vcard(..contact-of(row), leave-out: leave-out)
  let fits(payload) = {
    let across = cards.qr-modules(payload)
    across != none and code-side / across >= least-module
  }
  let left = ()
  let payload = card(left)
  for property in ("ADR", "TITLE") {
    if fits(payload) { break }
    left.push(property)
    payload = card(left)
  }
  let owner = if row != none { cards.cell-path(row, "name") } else { "organization.name" }
  let notes = []
  if left.len() > 0 {
    let what = (ADR: "address", TITLE: "job title")
    notes += qm.warn(owner, "The contact code leaves out the " + left.map(key => what.at(key)).join(" and ") + " to stay large enough for a phone to scan.")
  }
  if row != none and words(row.family_name) != "" {
    let parts = vcard.name-parts(words(row.name), family: words(row.family_name))
    if not parts.found {
      notes += qm.warn(cards.cell-path(row, "family_name"), "This family name is not in the name, so a phone files the contact under it with the whole name as the given names. Type it exactly as it appears in the name.")
    }
  }
  let who = if row != none and words(row.name) != "" { words(row.name) } else { words(org.name) }
  let across = cards.qr-modules(payload)
  let code = cards.qr(payload, side: code-side, alt: "QR code: the contact card of " + who, least: least-module, field: owner)
  if across == none { return (code: notes + code, quiet: none) }
  (code: notes + code, quiet: 4 * code-side / across)
}

// A logo back centres the logo, or the monogram over the rule. A contact back keeps the front's
// idea: the code stands on the foot at the left edge (its quiet white falls in the clear zone),
// and beside it the rule rides over whose contact it is, on the same foot.
#let back(row) = context qm.region("back", if d.back == "logo" {
  let mark = logo(height: back-logo-height, width: back-logo-width)
  align(center + horizon, if mark != none { mark } else if org.name != "" {
    let letters = text(font: serif, weight: "medium", size: monogram-size, tracking: 0.04em, top-edge: "cap-height", initials(org.name))
    stack(
      spacing: after-monogram,
      qm.region("organization.name", letters),
      qm.region("accent", line(length: rule-length, stroke: rule-weight + accent)),
    )
  })
} else if d.back == "contact_qr" {
  let made = contact-code(row)
  if made != none and made.quiet == none { made.code } else if made != none {
    let (code, quiet) = made
    let side = code-side - 2 * quiet
    place(top + left, dx: -quiet, dy: room - side - quiet, code)
    let name = if row != none { cards.cell(row, "name") } else { qm.ink(d, "organization.name") }
    if name != none {
      let column = side + code-gap
      let width = measure-width - column
      // In the sans, condensed to keep a long name to two lines; Cyrillic, which the sans lacks,
      // falls to the serif that prints it on the front.
      let caption = text(font: (sans, serif), weight: "medium", name)
      let widest = widest-word(name, word => text(font: (sans, serif), weight: "medium", word))
      if widest <= width { caption = whole-words(caption) }
      let lines = line-count(caption, width)
      place(top + left, dx: column, dy: room - (lines - 1) * step - after-rule, qm.region("accent", line(length: rule-length, stroke: rule-weight + accent)))
      place(bottom + left, dx: column, block(width: balanced(caption, width, least: calc.min(widest, width)), caption))
    }
  }
})

// A back with nothing to print is no back: the cards print one-sided, and the form says why.
#let has-back = if d.back == "logo" { org.logo != none or words(org.name) != "" } else if d.back == "contact_qr" {
  (if d.people.len() > 0 { d.people } else { (none,) }).any(says-anything)
} else { false }
#if d.back == "logo" and not has-back {
  qm.warn("back", "There is no logo or organisation name to print on the backs, so the cards print one-sided. Add a logo or the organisation's name, or choose Blank.")
} else if d.back == "contact_qr" and not has-back {
  qm.warn("back", "There is nothing to put in a contact code, so the cards print one-sided. Write a name or the organisation's details, or choose Blank.")
}

#cards.each-card(
  d.people,
  row => block(width: 100%, height: 100%, inset: clear, front(row)),
  back: if has-back { row => block(width: 100%, height: 100%, inset: clear, back(row)) },
  width: card.width,
  height: card.height,
  paper: paper,
  bleed: card.bleed,
  copies: if paper == none { 1 } else { auto },
)
