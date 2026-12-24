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
#let name-large = 17pt
#let name-size = 12.5pt
#let name-step = 14.4pt
#let name-shrunk = 12pt
#let name-floor = 9.5pt
#let spaced = 0.09em
#let dot-gap = 0.2em
#let monogram-size = 28pt
#let monogram-spaced = 0.04em
#let okina-close = 0.14em

// Space, baseline to baseline: the organisation to the name, the name to the title, the rule
// to the first contact line, and the least air between the title and the rule.
#let after-organization = 24pt
#let after-name = 12pt
#let after-organization-large = 28pt
#let after-name-large = 13.5pt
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
#let under-logo = 2.4pt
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

#for key in ("name", "address", "email", "phone", "website") {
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
#let separated(left, right) = [#left#h(dot-gap)~·~#h(dot-gap)#right]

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

// Both faces draw the ʻokina (U+02BB) with wide side bearings, so "Kaʻaihue" read as
// "Ka ʻ aihue". Closing them by `okina-close` on each side sets it as a letter of its word.
// Only spacing is added, no character, so the text still copies out as typed. Not in the
// tracked capitals of the organisation's line: a rule that splits a tracked run there makes it
// copy out of pypdf with a space before the ʻokina, so it keeps the face's own spacing.
#let okina-closed(body) = {
  show "ʻ": it => h(-okina-close) + it + h(-okina-close)
  body
}

#let name-text(body, size) = text(font: serif, weight: "medium", size: size, okina-closed(body))

#let words-of(name) = qm.str(name).split(regex("\s+")).filter(word => word != "")

// The widest word of `name` set by `setting`.
#let widest-word(name, setting) = words-of(name).map(word => measure(setting(word)).width).fold(0pt, calc.max)

// A name breaks only at its spaces, never at a hyphen inside a word, so the plate breaks it
// itself: the lines of `name` set by `setting` in `width`, as strings, the fewest it takes and
// then the most even (the narrowest width that still takes that many). A word wider than
// `width` keeps a line to itself. Nothing is boxed and no character is added, so the name
// copies out of the PDF and the Word file as typed.
#let lines-at-spaces(name, setting, width) = {
  let parts = words-of(name)
  let wide(line) = measure(setting(line)).width
  let fill(limit) = {
    let lines = ()
    for part in parts {
      if lines.len() > 0 and wide(lines.at(-1) + " " + part) <= limit {
        lines.at(-1) = lines.at(-1) + " " + part
      } else { lines.push(part) }
    }
    lines
  }
  let lines = fill(width)
  let widest = parts.map(wide).fold(0pt, calc.max)
  if lines.len() < 2 or widest > width { return lines }
  if fill(widest).len() <= lines.len() { return fill(widest) }
  let (low, high) = (widest, width)
  for _ in range(10) {
    let middle = (low + high) / 2
    if fill(middle).len() > lines.len() { low = middle } else { high = middle }
  }
  fill(high)
}

// The lines set by `setting`, one under the next, in a block `width` wide or as wide as the
// widest, so that none can wrap again (at a hyphen) inside it. `wrap` takes the set lines.
// Each break keeps the typed space before it: Typst drops a space at a line's end, so the page
// is the same, but the heading's text, and so the PDF's bookmark, reads the name as typed.
#let set-lines(lines, setting, width, wrap: body => body) = {
  let widest = lines.map(line => measure(setting(line)).width).fold(width, calc.max)
  block(width: widest, wrap(setting(lines.map(line => [#line]).join([ #linebreak()]))))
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

#let named(body) = heading(level: 1, bookmarked: paper == none, outlined: false, body)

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
  let setting = word => name-text(word, name-size)
  if lines-at-spaces(name, setting, width).len() == 2 and widest-word(name, setting) <= width { found.push((name-size, 2)) }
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

// `large` sets the name at `name-large` on one line. `probe` draws nothing and says whether the
// card holds it so.
#let front-of(row, large: false, probe: false) = {
  let after-organization = if large { after-organization-large } else { after-organization }
  let after-name = if large { after-name-large } else { after-name }
  let name-size = if large { name-large } else { name-size }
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
    qm.warn("organization.name", "The organization's name takes " + str(heading-lines) + " lines beside its logo. Shorten it, or leave it blank where the logo says it.")
  }

  let name = if person { cards.curled(words(row.name)) } else if not wordmark { cards.curled(words(org.name)) }
  if name == "" { name = none }
  let name-field = if person { cards.cell-path(row, "name") } else { "organization.name" }
  let title = if person { cards.cell(row, "job_title") }
  let pronouns = if person { cards.cell(row, "pronouns") }

  // The contact lines, from the foot up. A person with no number or address of their own
  // prints the organisation's.
  let phone = if person { cards.cell(row, "phone") }
  if phone == none { phone = qm.ink(d, "organization.phone") }
  let website = qm.ink(d, "organization.website")
  let email = if person { cards.cell(row, "email") }
  let email-field = if email != none { cards.cell-path(row, "email") } else { "organization.email" }
  if email == none { email = qm.ink(d, "organization.email") }
  // Each is typed back in as it reads, so an apostrophe in an address stays straight.
  let (phone, website, email) = (phone, website, email).map(it => if it != none {
    set smartquote(enabled: false)
    it
  })
  let base = ()
  if email != none {
    let wide = measure(email).width
    if wide > measure-width {
      qm.warn(email-field, "This address is too long for one line of the card, so it prints smaller than the 8 pt a print shop asks for. Shorten it if you can.")
      base.push(text(size: small * (measure-width / wide), email))
    } else { base.push(email) }
  }
  if phone != none and website != none and measure(separated(phone, website)).width <= measure-width {
    base.push(separated(phone, website))
  } else {
    if phone != none { base.push(phone) }
    if website != none { base.push(website) }
  }
  // The address on one line, its lines joined by commas; where that is too wide, as typed; and,
  // only where the card holds nothing else, its lines joined as far as each line allows.
  let address = lines-of(org.address).map(cards.curled)
  let joined = address.join(", ", default: "")
  let typed = if address.len() == 0 { () } else if measure(okina-closed(joined)).width <= measure-width { (joined,) } else { address }
  let packed = address.fold((), (lines, line) => if lines.len() > 0 and measure(okina-closed(lines.at(-1) + ", " + line)).width <= measure-width {
    lines.slice(0, -1) + (lines.at(-1) + ", " + line,)
  } else { lines + (line,) })
  let contacts-with(address) = (base + address.map(line => qm.region("organization.address", line))).map(okina-closed)
  // The rule rides over the contact lines; with none, where it would stand over three.
  let rule-over(contacts) = {
    let lines = contacts.map(line => line-count(line, measure-width)).sum(default: 0)
    room - ((if lines > 0 { lines } else { 3 }) - 1) * step - after-rule
  }

  // The name and the title, set the first way that leaves air above the rule. With no line of
  // the organisation above it (on the organisation's own card, or with no name and no wordmark)
  // the name takes the top line, beside the logo as the organisation's capitals would.
  let on-top = heading-line == none and not wordmark
  let name-width = if on-top { heading-width } else { measure-width }
  let name-at = org-cap + (heading-lines - 1) * step + after-organization
  if on-top { name-at = name-cap(name-size) } else if wordmark {
    name-at = measure(mark).height + after-organization
  } else if mark != none {
    name-at = calc.max(name-at, measure(mark).height + name-ascent + under-logo)
  }
  let title = if title != none { okina-closed(title) }
  let pronouns = if pronouns != none { okina-closed(pronouns) }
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
  let settings = if name == none { () } else if large {
    if measure(name-text(name, name-large)).width <= name-width { ((name-large, 1),) } else { () }
  } else { name-settings(name, name-width) }
  let ends(setting) = {
    let (size, lines) = setting
    name-at + (lines - 1) * name-step + if title-lines > 0 { after-name + (title-lines - 1) * step } else { 0pt }
  }
  let fits-under(rule-at) = settings.find(setting => ends(setting) + least-air <= rule-at)
  let contacts = contacts-with(typed)
  let rule-at = rule-over(contacts)
  let setting = fits-under(rule-at)
  if probe { return name == none or setting != none }
  if setting == none and packed.len() < typed.len() {
    contacts = contacts-with(packed)
    rule-at = rule-over(contacts)
    setting = fits-under(rule-at)
  }
  if name != none and setting == none {
    if settings.len() == 0 {
      setting = (name-floor, 2)
      qm.warn(name-field, "This name is too long for the card, even on two lines. Shorten it.")
    } else {
      // The way that ends highest, so the rule crosses as little as it can.
      setting = settings.sorted(key: setting => ends(setting)).first()
      qm.warn(name-field, "This card holds more than fits: shorten the name, the job title or the organization's address.")
    }
  }

  if mark != none { place(top + if wordmark { left } else { right }, mark) }
  if heading-line != none {
    place(top + left, dy: org-cap, block(width: balanced(heading-line, heading-width), heading-line))
  }
  if name != none {
    let (size, _) = setting
    if on-top { name-at = name-cap(size) }
    let setting = line => name-text(line, size)
    let lines = lines-at-spaces(name, setting, name-width)
    place(top + left, dy: name-at, qm.region(name-field, {
      set par(leading: name-step)
      set-lines(lines, setting, name-width, wrap: named)
    }))
    if titles.len() > 0 {
      let below = name-at + (lines.len() - 1) * name-step + after-name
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

// A team's names print large where every card of the team holds its own so, and else all by
// `name-settings`, so that no one's name stands above a colleague's.
#let front(row) = context {
  let everyone = if d.people.len() > 0 { d.people } else { (none,) }
  front-of(row, large: everyone.all(row => front-of(row, large: true, probe: true)))
}

// The back

// The monogram: the first letter of each word of the organisation's name, but the small words
// and a closing word that says what kind of firm it is ("Saltmarsh & Reed Architects" is SR);
// at most three. The kind goes only while a word that is not small is left, so "The Studio" is
// S; a name of small words alone gives the first letter of each.
#let initials(name) = {
  let small-words = ("and", "of", "the", "for", "&", "+")
  let kinds = (
    "architects", "associates", "co", "co.", "company", "corp", "corp.", "engineers", "gmbh", "group",
    "inc", "inc.", "llc", "llp", "ltd", "ltd.", "limited", "partners", "plc", "studio", "studios",
  )
  let small(word) = lower(word) in small-words
  let parts = words-of(words(name))
  while (
    parts.len() > 1 and lower(parts.last().trim(",")) in kinds and parts.slice(0, -1).any(word => not small(word))
  ) { parts = parts.slice(0, -1) }
  // A word's first letter or figure, past any quote or bracket before it, and past an ʻokina or
  // other modifier letter, so "ʻIolani" gives I.
  let first(word) = word.clusters().find(cluster => cluster.match(regex("^[\\p{L}\\p{N}--\\p{Lm}]")) != none)
  let pieces = parts.join(" ", default: "").split(regex("[\\s-]+")).filter(word => word != "")
  let letters = pieces.filter(word => not small(word)).map(first).filter(letter => letter != none)
  if letters.len() == 0 { letters = pieces.map(first).filter(letter => letter != none) }
  letters.slice(0, calc.min(letters.len(), 3)).map(upper).join(default: "")
}

// What a contact code holds for `row` (the organisation's for `none`), as the arguments of
// `vcard.vcard`: the organisation's phone and email where the person has none, as the card prints.
#let contact-of(row) = {
  let field(key) = if row != none { words(row.at(key)) } else { "" }
  (
    name: field("name"),
    family: field("family_name"),
    organization: words(org.name),
    title: field("job_title"),
    phone: if field("phone") != "" { field("phone") } else { words(org.phone) },
    email: if field("email") != "" { field("email") } else { words(org.email) },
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
// and beside it the rule rides over whose contact it is, on the same foot. A logo keeps its corner.
#let back(row) = context qm.region("back", if d.back == "logo" {
  let mark = logo(height: back-logo-height, width: back-logo-width)
  align(center + horizon, if mark != none { mark } else if initials(org.name) != "" {
    let letters = text(font: serif, weight: "medium", size: monogram-size, tracking: monogram-spaced, top-edge: "cap-height", initials(org.name))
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
    let mark = logo()
    if mark != none { place(top + right, mark) }
    let name = cards.curled(if row != none { words(row.name) } else { words(org.name) })
    let name-field = if row != none { cards.cell-path(row, "name") } else { "organization.name" }
    if name != "" {
      let column = side + code-gap
      let width = measure-width - column
      // In the sans, condensed to keep a long name to two lines; Cyrillic, which the sans lacks,
      // falls to the serif that prints it on the front. A word too wide for the column is set
      // smaller to fit, as a long email is on the front.
      let size = small
      let widest = widest-word(name, word => text(font: (sans, serif), weight: "medium", okina-closed(word)))
      if widest > width {
        size = small * (width / widest)
        qm.warn(name-field, "A word of this name is too long for its line beside the contact code, so it prints there smaller than the 8 pt a print shop asks for. Shorten it if you can.")
      }
      let setting = line => text(font: (sans, serif), weight: "medium", size: size, okina-closed(line))
      let lines = lines-at-spaces(name, setting, width)
      place(top + left, dx: column, dy: room - (lines.len() - 1) * step - after-rule, qm.region("accent", line(length: rule-length, stroke: rule-weight + accent)))
      place(bottom + left, dx: column, qm.region(name-field, set-lines(lines, setting, width)))
    }
  }
})

// A back with nothing to print is no back: the cards print one-sided, and the form says why.
#let has-back = if d.back == "logo" { org.logo != none or initials(org.name) != "" } else if d.back == "contact_qr" {
  (if d.people.len() > 0 { d.people } else { (none,) }).any(says-anything)
} else { false }
#if d.back == "logo" and not has-back {
  qm.warn("back", "There is no logo, and no letter in the organization's name to make initials of, to print on the backs, so the cards print one-sided. Add a logo or the organization's name, or choose Blank.")
} else if d.back == "contact_qr" and not has-back {
  qm.warn("back", "There is nothing to put in a contact code, so the cards print one-sided. Write a name or the organization's details, or choose Blank.")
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
