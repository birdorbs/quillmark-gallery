#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/cards-kit:0.1.0" as cards
#import "vcard.typ"

#let d = qm.data
#let org = d.organization

// Palette: black for every word, one accent for the rule and the monogram.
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
#let name-shrunk = 11pt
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
#let least-module = 0.34mm
#let papers = (print_shop: none, letter_sheet: "us_letter", a4_sheet: "a4")
#let paper = papers.at(d.print_on, default: none)

// The letters each face prints.
#let sans-letters = regex("[\u{0020}-\u{007E}\u{00A0}-\u{017F}\u{018F}\u{0192}\u{01A0}-\u{01A1}\u{01AF}-\u{01B0}\u{01CD}-\u{01DC}\u{01FA}-\u{01FF}\u{0218}-\u{021B}\u{0237}\u{0259}\u{02BB}-\u{02BC}\u{02C6}-\u{02C7}\u{02D8}-\u{02DD}\u{0300}-\u{0304}\u{0306}-\u{030C}\u{0312}\u{0315}\u{031B}\u{0323}\u{0326}-\u{0328}\u{03C0}\u{0E3F}\u{1E80}-\u{1E85}\u{1E9E}\u{1EA0}-\u{1EF9}\u{2013}-\u{2014}\u{2018}-\u{201A}\u{201C}-\u{201E}\u{2020}-\u{2022}\u{2026}\u{2030}\u{2032}-\u{2033}\u{2039}-\u{203A}\u{2044}\u{2070}\u{2074}-\u{2079}\u{2080}-\u{2089}\u{20A1}\u{20A4}\u{20A6}\u{20A8}-\u{20AE}\u{20B1}-\u{20B2}\u{20B4}-\u{20B5}\u{20B8}-\u{20BA}\u{20BD}\u{20BF}\u{2113}\u{2116}\u{2122}\u{2126}\u{212E}\u{2150}-\u{2151}\u{2153}-\u{215E}\u{2190}-\u{2199}\u{21A9}-\u{21AA}\u{21B0}-\u{21B3}\u{21B6}-\u{21B7}\u{21BA}-\u{21BB}\u{21C4}\u{21C6}\u{2202}\u{2206}\u{220F}\u{2211}-\u{2212}\u{2215}\u{221A}\u{221E}\u{222B}\u{2248}\u{2260}\u{2264}-\u{2265}\u{25CA}\u{2713}\u{274C}\u{2B0E}-\u{2B11}\u{FB01}-\u{FB02}]")
#let serif-letters = regex("[\u{0020}-\u{007E}\u{00A0}-\u{017E}\u{018F}\u{0192}\u{01A0}-\u{01A1}\u{01AF}-\u{01B0}\u{01FA}-\u{01FF}\u{0218}-\u{021B}\u{0237}\u{0259}\u{02BB}-\u{02BC}\u{02C6}-\u{02C7}\u{02D8}-\u{02DD}\u{0300}-\u{0304}\u{0306}-\u{030C}\u{0312}\u{0315}\u{031B}\u{0323}\u{0326}-\u{0328}\u{03C0}\u{0400}-\u{045F}\u{0472}-\u{0473}\u{0490}-\u{049D}\u{04A0}-\u{04A5}\u{04AA}-\u{04AB}\u{04AE}-\u{04B3}\u{04B6}-\u{04BB}\u{04C0}-\u{04C2}\u{04CF}-\u{04D9}\u{04DC}-\u{04DF}\u{04E2}-\u{04E9}\u{04EE}-\u{04F5}\u{04F8}-\u{04F9}\u{0E3F}\u{1E80}-\u{1E85}\u{1E9E}\u{1EA0}-\u{1EF9}\u{2013}-\u{2014}\u{2018}-\u{201A}\u{201C}-\u{201E}\u{2020}-\u{2022}\u{2026}\u{2030}\u{2032}-\u{2033}\u{2039}-\u{203A}\u{2044}\u{2070}\u{2074}-\u{2079}\u{2080}-\u{2089}\u{20A1}\u{20A4}\u{20A6}\u{20A8}-\u{20AE}\u{20B1}-\u{20B2}\u{20B4}-\u{20B5}\u{20B8}-\u{20BA}\u{20BD}\u{20BF}\u{2113}\u{2116}\u{2122}\u{2126}\u{212E}\u{2150}-\u{2151}\u{2153}-\u{215E}\u{2190}-\u{2199}\u{21A9}-\u{21AA}\u{21B0}-\u{21B3}\u{21B6}-\u{21B7}\u{21BA}-\u{21BB}\u{21C4}\u{21C6}\u{2202}\u{2206}\u{220F}\u{2211}-\u{2212}\u{221A}\u{221E}\u{222B}\u{2248}\u{2260}\u{2264}-\u{2265}\u{25CA}\u{2713}\u{274C}\u{2B0E}-\u{2B11}\u{FB01}-\u{FB02}]")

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
  number-width: "tabular",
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

// A name breaks only at its spaces, never at a hyphen inside a word.
#let name-text(body, size) = {
  show regex("\S+"): box
  text(font: serif, weight: "medium", size: size, body)
}

// The narrowest width at which `body` still takes as many lines as at `width`, so that a
// heading of two lines breaks into two of about the same length.
#let balanced(body, width, leading: step) = {
  let lines = line-count(body, width, leading: leading)
  if lines < 2 { return width }
  let (low, high) = (width / lines, width)
  for _ in range(10) {
    let middle = (low + high) / 2
    if line-count(body, middle, leading: leading) > lines { low = middle } else { high = middle }
  }
  high
}

#let named(body, size) = heading(level: 1, bookmarked: paper == none, outlined: false, name-text(body, size))

// The ways to set a name, best first: one line, shrinking a little; two lines; one line
// shrinking to the floor. Each is (size, lines).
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
  let widest = qm.str(name).split(" ").map(word => measure(name-text(word, name-size)).width).fold(0pt, calc.max)
  if wrapped == 2 and widest <= width { found.push((name-size, 2)) }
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
  let rule-at = room - (calc.max(contact-lines, 3) - 1) * step - after-rule
  if contact-lines > 0 { rule-at = room - (contact-lines - 1) * step - after-rule }

  // The name and the title, set the first way that leaves air above the rule.
  let name-at = org-cap + (heading-lines - 1) * step + after-organization
  if wordmark { name-at = measure(mark).height + after-organization } else if mark != none {
    name-at = calc.max(name-at, measure(mark).height + name-ascent + 2.4pt)
  }
  let title-block(width) = if title != none {
    let title = text(weight: "medium", title)
    let joined = if pronouns != none { separated(title, pronouns) }
    if joined != none and line-count(joined, width) == line-count(title, width) { (joined,) } else {
      (title,) + if pronouns != none { (pronouns,) } else { () }
    }
  } else if pronouns != none { (pronouns,) } else { () }
  let titles = title-block(measure-width)
  let title-lines = titles.map(line => line-count(line, measure-width)).sum(default: 0)
  if title != none and line-count(text(weight: "medium", title), measure-width) > 2 {
    qm.warn(cards.cell-path(row, "job_title"), "This title takes more than two lines. Shorten it.")
  }
  let settings = if name != none { name-settings(name, measure-width) } else { () }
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
    let width = balanced(name-text(name, size), measure-width, leading: name-step)
    place(top + left, dy: name-at, block(width: width, { set par(leading: name-step); named(name, size) }))
    if titles.len() > 0 {
      let below = name-at + (lines - 1) * name-step + after-name
      let width = balanced(titles.first(), measure-width)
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

#let initials(name) = {
  let small-words = ("and", "of", "the", "for", "&", "+")
  let letters = (
    words(name).split(regex("[\s-]+")).filter(word => word != "" and lower(word) not in small-words)
  ).map(word => upper(word.clusters().first()))
  letters.slice(0, calc.min(letters.len(), 3)).join()
}

#let contact-code(row) = {
  let field(key) = if row != none { words(row.at(key)) } else { "" }
  let card(leave-out) = vcard.vcard(
    name: field("name"),
    family: field("family_name"),
    organization: words(org.name),
    title: field("job_title"),
    phone: if field("phone") != "" { field("phone") } else { words(org.phone) },
    email: field("email"),
    website: words(org.website),
    address: lines-of(org.address),
    leave-out: leave-out,
  )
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
  if left.len() > 0 {
    let what = (ADR: "address", TITLE: "job title")
    qm.warn(owner, "The contact code leaves out the " + left.map(key => what.at(key)).join(" and ") + " to stay large enough for a phone to scan.")
  }
  if row != none and words(row.family_name) != "" {
    let parts = vcard.name-parts(words(row.name), family: words(row.family_name))
    if not parts.found {
      qm.warn(cards.cell-path(row, "family_name"), "This family name is not in the name, so a phone files the contact under it with the whole name as the given names. Type it exactly as it appears in the name.")
    }
  }
  let who = if row != none and field("name") != "" { field("name") } else { words(org.name) }
  cards.qr(payload, side: code-side, alt: "QR code: the contact card of " + who, least: least-module, field: owner)
}

#let back(row) = context qm.region("back", align(center + horizon, if d.back == "logo" {
  let mark = logo(height: back-logo-height, width: back-logo-width)
  if mark != none { mark } else if org.name != "" {
    let letters = text(font: serif, weight: "medium", size: monogram-size, tracking: 0.04em, top-edge: "cap-height", initials(org.name))
    stack(
      spacing: after-monogram,
      qm.region("organization.name", letters),
      qm.region("accent", line(length: rule-length, stroke: rule-weight + accent)),
    )
  }
} else if d.back == "contact_qr" {
  let code = contact-code(row)
  let website = qm.ink(d, "organization.website")
  if website != none and code != none {
    block(height: code-side + after-name, { code; place(bottom + center, website) })
  } else { code }
}))

#cards.each-card(
  d.people,
  row => block(width: 100%, height: 100%, inset: clear, front(row)),
  back: if d.back in ("logo", "contact_qr") { row => block(width: 100%, height: 100%, inset: clear, back(row)) },
  width: card.width,
  height: card.height,
  paper: paper,
  bleed: card.bleed,
  copies: if paper == none { 1 } else { auto },
)
