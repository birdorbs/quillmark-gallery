// A person's contact card as vCard 3.0 (RFC 2426), for a QR code. Every argument is a string.
// Lines end in CRLF and are not folded, since a QR reader takes one line of any length.

#let _words(value) = value.split(regex("\s+")).filter(word => word != "")
#let _squash(value) = _words(value).join(" ", default: "")

/// The generational suffixes read as suffixes even without a comma ("Martin Ruiz Jr."). `V` is
/// left out, since a closing V is as often an initial ("Anand V").
#let generations = ("Jr", "Jr.", "Sr", "Sr.", "II", "III", "IV")

/// The titles that open a name, with a full stop or without ("Dr. Henry Banks").
#let titles = ("dr", "mr", "mrs", "ms", "mx", "miss", "prof", "rev", "sir", "dame")

/// A text value with `\`, `,`, `;` and line breaks escaped, as RFC 2426 section 4 asks.
#let escape(value) = (
  value.replace("\\", "\\\\").replace(",", "\\,").replace(";", "\\;").replace(regex("\r\n|\r|\n"), "\\n")
)

/// The parts of `N` for a name as printed. What follows the first comma is the suffixes, one at
/// each further comma ("Dana Whitcombe, PE"); a generation (`generations`) that ends the name
/// before the comma, after at least two other words, is the first suffix ("Martin Ruiz Jr."),
/// unless `family` ends with it. The titles (`titles`) that open the name are the prefix. The
/// family name is `family` where it is given and found among the words left, otherwise the last
/// of them; the given names are the rest. `found` is false where `family` is given and not
/// found: all the words left are then the given names.
#let name-parts(name, family: "") = {
  let name = _squash(name)
  let comma = name.position(",")
  let before = if comma == none { name } else { name.slice(0, comma).trim() }
  let suffixes = if comma == none { () } else {
    name.slice(comma + 1).split(",").map(_squash).filter(part => part != "")
  }
  let words = _words(before)
  let family = _squash(family)
  let last = words.at(-1, default: "")
  if words.len() >= 3 and last in generations and _words(family).at(-1, default: "") != last {
    suffixes = (last,) + suffixes
    words = words.slice(0, -1)
  }
  let prefix = ()
  while words.len() > 1 and lower(words.first().trim(".", at: end)) in titles {
    prefix.push(words.remove(0))
  }
  if family == "" {
    return (
      family: words.at(-1, default: ""),
      given: words.slice(0, calc.max(words.len() - 1, 0)).join(" ", default: ""),
      prefix: prefix,
      suffixes: suffixes,
      found: true,
    )
  }
  let sought = _words(lower(family))
  let lowered = words.map(lower)
  let at = range(words.len() - sought.len() + 1).find(i => lowered.slice(i, i + sought.len()) == sought)
  if at == none {
    return (family: family, given: words.join(" ", default: ""), prefix: prefix, suffixes: suffixes, found: false)
  }
  (
    family: words.slice(at, at + sought.len()).join(" "),
    given: (words.slice(0, at) + words.slice(at + sought.len())).join(" ", default: ""),
    prefix: prefix,
    suffixes: suffixes,
    found: true,
  )
}

/// A website as a URL: `https://` is added where it does not open with a scheme and `//`.
#let url(website) = {
  let website = website.trim()
  if website == "" or website.match(regex("^[A-Za-z][A-Za-z0-9+.-]*://")) != none { website } else {
    "https://" + website
  }
}

/// The vCard. `address` is an array of lines, kept in the street part of `ADR`. `leave-out`
/// names properties to drop, such as `("ADR",)`. With no name the card is the organisation's.
#let vcard(
  name: "",
  family: "",
  organization: "",
  title: "",
  phone: "",
  email: "",
  website: "",
  address: (),
  leave-out: (),
) = {
  let n = name-parts(name, family: family)
  let organization = _squash(organization)
  let person = _squash(name) != ""
  let address = address.map(_squash).filter(line => line != "")
  let lines = ("BEGIN:VCARD", "VERSION:3.0")
  lines.push("N:" + (
    escape(n.family),
    escape(n.given),
    "",
    n.prefix.map(escape).join(",", default: ""),
    n.suffixes.map(escape).join(",", default: ""),
  ).join(";"))
  lines.push("FN:" + escape(if person { _squash(name) } else { organization }))
  let properties = (
    ORG: escape(organization),
    TITLE: if person { escape(_squash(title)) } else { "" },
    "TEL;TYPE=WORK,VOICE": _squash(phone),
    "EMAIL;TYPE=INTERNET": email.trim(),
    URL: url(website),
    "ADR;TYPE=WORK": if address.len() > 0 { ";;" + address.map(escape).join("\\n") + ";;;;" } else { "" },
  )
  for (key, value) in properties {
    if value != "" and key.split(";").first() not in leave-out { lines.push(key + ":" + value) }
  }
  if not person and organization != "" { lines.push("X-ABShowAs:COMPANY") }
  lines.push("END:VCARD")
  lines.join("\r\n") + "\r\n"
}
