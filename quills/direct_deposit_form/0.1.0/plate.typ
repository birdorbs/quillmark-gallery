#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/money-kit:0.1.0" as money-kit

#let d = qm.data

#let ink = rgb("#1F3A5F")
#let tint = ink.lighten(90%)
#let face = "Atkinson Hyperlegible Next"
#let size = (title: 24pt, head: 12.5pt, value: 12pt, body: 10pt, small: 9pt)
#let weight = (name: 600, value: 600, strong: 700)

#let frame = 184mm
#let hang = 6mm
#let margin = 10mm
#let measure-width = frame - hang
#let gutter = 10mm
#let space-height = 8mm
#let comb-height = 9mm
#let signature-height = 10mm
#let label-height = 3.6mm
#let tick-size = 4mm
#let cell = 5mm
#let rule = 0.5pt
#let section-rule = 1pt + ink
#let comb-rule = 0.75pt
#let wrap-leading = 1.7mm
#let gap = (section: 2.8mm, head: 2.2mm, inside: 2mm, panel: 3mm, label: 0.8mm, signature: 3mm, header: 1.9mm, title: 3mm, instructions: 3.2mm)
// What the page has to spare goes to the spaces between its parts in these shares, up to `most` a share, and
// the rest above the payroll band.
#let share = (section: 1, head: 0.6, panel: 0.8, signature: 0.4, foot: 3, most: 4mm)

#let widths = (
  employee: (75mm, 40mm, 43mm),
  panel-top: (75mm, 93mm),
  panel-bottom: (9 * cell, 17 * cell, 28mm),
  signature: (55mm, 65mm, 38mm),
)
#let header-column = 90mm
#let answer-at = 9 * cell + gutter
#let choice-pitch = 43mm
#let stop-width = 110mm
#let logo-box = (width: 20mm, height: 12mm)
#let logo-gutter = 4mm
#let key-height = (edge: 7mm, labels: 5mm)
#let key-label-room = 60mm
#let office = (label: 24mm, gutter: 4mm, inset: (x: 1.4mm, top: 1.2mm), band: (left: hang, right: 3mm, y: 1.6mm))
#let routing-cells = 9
#let account-cells = 17

#let action = d.action
#let stopping = action == "stop"
#let rows = d.accounts.slice(0, calc.min(d.accounts.len(), 3))

#set document(
  title: "Direct deposit form",
  author: if d.employer.name != "" { qm.str(d.employer.name) } else { () },
)
#let paper = if d.paper == "a4" { (name: "a4", width: 210mm) } else { (name: "us-letter", width: 215.9mm) }
#set page(
  paper: paper.name,
  margin: (y: margin, x: (paper.width - frame) / 2),
  footer-descent: 2.6mm,
  footer: text(size: size.small)[This form holds bank account numbers. Keep it in a locked file, and never send it by email.],
)
#set text(font: face, size: size.body, lang: "en", region: "us", hyphenate: false)
#set par(leading: 0.42em, spacing: 0.6em)
#set block(spacing: 0pt)

#show heading: set block(above: 0pt, below: 0pt)
#show heading.where(level: 1): set text(size: size.title, weight: weight.strong)
#show heading.where(level: 2): set text(size: size.head, weight: weight.strong)

// The cleaned string of a text field, and its characters with separators taken out.
#let plain(value) = if value == "" { "" } else { qm.str(value) }
#let compact(value, separators) = plain(value).replace(separators, "")
#let routing-separators = regex("[\s.\-]")
#let account-separators = regex("[\s\-]")

#let routing-problem(digits) = {
  if digits.match(regex("^[0-9]*$")) == none {
    return "A routing number holds only digits. Check for a letter O, l or I typed in place of 0 or 1."
  }
  if digits.clusters().len() != 9 {
    return "A routing number has nine digits. Copy all nine from the bottom of a check, or ask your bank."
  }
  let prefix = int(digits.slice(0, 2))
  if not (prefix <= 12 or (prefix >= 21 and prefix <= 32) or (prefix >= 61 and prefix <= 72)) {
    return "A routing number starts with 00 to 12, 21 to 32 or 61 to 72, so the first two digits look wrong. Copy it again from the bottom of a check, or ask your bank."
  }
  let n = digits.clusters().map(int)
  let sum = 3 * (n.at(0) + n.at(3) + n.at(6)) + 7 * (n.at(1) + n.at(4) + n.at(7)) + n.at(2) + n.at(5) + n.at(8)
  if calc.rem(sum, 10) != 0 {
    return "This routing number fails its check digit. Copy it again from the bottom of a check, or ask your bank."
  }
  none
}

#let account-problem(characters) = {
  if characters.match(regex("^[A-Za-z0-9]*$")) == none {
    "An account number holds only letters and digits. Copy it again from your check or statement."
  } else if characters.clusters().len() > account-cells {
    "An account number has at most 17 characters. If you copied the check number after it, leave that off."
  }
}

#let not-latin = regex("[\p{L}--\p{Latin}]")
#let warn-script(field, value) = if plain(value).match(not-latin) != none {
  qm.warn(field, "The form prints Latin letters only. Write this as payroll’s records and your bank have it.")
}

// An account row nobody has typed in prints as an empty panel and takes no part in the checks.
#let filled(row) = (
  (row.bank_name, row.routing, row.account_number, row.account_type).any(value => value != "")
    or row.deposit != "rest"
    or row.figure != 0
)

// Marks and spaces

#let tick(on) = box(
  width: tick-size,
  height: tick-size,
  baseline: 0.75mm,
  stroke: comb-rule,
  if on {
    place(figure(alt: "Ticked", numbering: none, outlined: false, gap: 0pt, box()))
    let stroke = (paint: black, thickness: 1.1pt, cap: "round")
    place(line(start: (0.8mm, 2.1mm), end: (1.65mm, 3.05mm), stroke: stroke))
    place(line(start: (1.65mm, 3.05mm), end: (3.25mm, 0.85mm), stroke: stroke))
  },
)
#let option(on, words) = box[#tick(on)#h(1.6mm)#words]
#let choices(..options) = grid(
  columns: (choice-pitch,) * (options.pos().len() - 1) + (auto,),
  align: left + horizon,
  ..options,
)

#let label(words) = block(height: label-height, text(size: size.small, words))

// A typed value prints on one line at 12 pt, down to 10 pt where it must, the size of its label;
// past that it wraps to two lines, and only a value that two lines cannot hold is cut and warns.
#let write-on(width: 100%, height: space-height, fill: none, stroke: rule, field: none, body) = block(
  width: width,
  height: height,
  stroke: stroke,
  fill: fill,
  inset: (x: 1.6mm),
  if body != none and body != [] {
    align(left + horizon, layout(region => {
      let set-in(size) = text(size: size, weight: weight.value, top-edge: "ascender", bottom-edge: "descender", body)
      let natural = measure(set-in(size.value)).width
      if natural <= region.width { return box(set-in(size.value)) }
      // The inner box keeps the shrunk value from wrapping on a rounding error; nothing is clipped, so no letter's edge is lost.
      let fit = size.value * (region.width / natural)
      if fit >= size.body { return box(width: region.width, box(width: natural, set-in(fit))) }
      // Past that it wraps at 10 pt. Only a word wider than the whole space, such as "TELECOMMUNICATIONS"
      // in the department, sets the two lines smaller, down to 9 pt.
      let lines(body, at) = {
        set par(leading: wrap-leading)
        text(size: at, weight: weight.value, top-edge: "cap-height", bottom-edge: "baseline", body)
      }
      let wrap(at) = block(width: region.width, lines(body, at))
      let two = measure(block(width: region.width, lines([X \ X], size.body))).height + 0.01pt
      // A word wider than the space overruns its line, and a measure held to the width then reports the width itself.
      let fits(at) = measure(wrap(at)).height <= two and measure(lines(body, at), width: region.width).width < region.width - 0.01pt
      for at in (size.body, 9.75pt, 9.5pt, 9.25pt, size.small) {
        if fits(at) { return box(height: region.height, align(horizon, wrap(at))) }
      }
      if field != none { qm.warn(field, "This is too long for its space on the form. Shorten it to fit.") }
      box(width: region.width, height: region.height, clip: true, align(horizon, wrap(size.small)))
    }))
  },
)

#let space(words, value: none, height: space-height, fill: none, field: none) = {
  label(words)
  v(gap.label)
  write-on(height: height, fill: fill, field: field, value)
}

#let comb(characters, cells) = grid(
  columns: (cell,) * cells,
  rows: comb-height,
  stroke: (x, y) => (
    top: comb-rule,
    bottom: comb-rule,
    left: if x == 0 { comb-rule } else { rule },
    right: if x == cells - 1 { comb-rule } else { none },
  ),
  align: center + horizon,
  ..range(cells).map(i => text(size: size.value, weight: weight.value, characters.at(i, default: ""))),
)

#let indented(body) = pad(left: hang, body)

// Header

#let address-lines = plain(d.employer.address).split("\n").map(line => line.trim()).filter(line => line != "")
#let address-line = address-lines.join(", ")
#let contact = (qm.ink(d, "employer.phone"), qm.ink(d, "employer.email")).filter(part => part != none)
#let employer-lines = (
  ("employer.name", text(weight: weight.name, qm.ink(d, "employer.name"))),
  ("employer.address", if address-line != none { qm.region("employer.address", address-line) }),
  (if d.employer.phone != "" { "employer.phone" } else { "employer.email" }, contact.join[ · ]),
).filter(((_, body)) => body != none)

// A header line keeps to one line at 10 pt, smaller where it must, down to 9 pt. The employer's name heads
// the block, so no line under it prints larger than the name: a long name shrinks the block together and
// the block keeps its height, which the fullest pages need. Past 9 pt a line wraps inside its column,
// clipped to it, and warns; an address wraps between two of its typed lines.
#let fitted(body) = {
  let natural = measure(body).width
  if natural <= header-column { size.body } else { size.body * ((header-column - 0.1pt) / natural) }
}
#let header-line(field, body, most: size.body) = context {
  let at = calc.min(most, fitted(body))
  if at >= size.small - 0.01pt { return block(text(size: at, body)) }
  qm.warn(field, "This is too long for its space on the form. Shorten it to fit.")
  let wrapped = if field == "employer.address" and address-lines.len() > 1 {
    qm.region(field, [#address-lines.slice(0, -1).join(", "),\ #address-lines.last()])
  } else { body }
  block(width: header-column, clip: true, text(size: size.small, bottom-edge: "descender", wrapped))
}

#let logo = {
  let tall = qm.image(d.employer, "logo", decorative: true, height: logo-box.height)
  if tall != none {
    context if measure(tall).width > logo-box.width {
      box(height: logo-box.height, align(horizon, qm.image(d.employer, "logo", decorative: true, width: logo-box.width)))
    } else { tall }
  }
}

#let form(unit) = [
#let space-of(part) = gap.at(part) + share.at(part) * unit

// A section opens on a rule with its number in the margin column. One that is `inline` is a single line, its
// answer beside its heading, midway between its rule and the next.
#let section(number, title, answer: none, inline: false) = {
  v(space-of("section"))
  line(length: frame, stroke: section-rule)
  v(space-of(if inline { "section" } else { "head" }))
  let head = heading(level: 2)[#box(width: hang, text(fill: ink, str(number) + " "))#title]
  if answer == none { head } else {
    grid(columns: (hang + answer-at, 1fr), align: left + horizon, head, answer)
  }
  if not inline { v(space-of("head")) }
}

#grid(
  columns: (1fr, header-column),
  align: (left + top, right + top),
  grid(
    columns: if logo != none { (auto, 1fr) } else { (1fr,) },
    column-gutter: logo-gutter,
    align: left + bottom,
    ..if logo != none { (logo,) },
    {
      heading(level: 1)[Direct deposit form]
      if d.employer.form_number != "" {
        v(gap.title)
        text(size: size.small, qm.ink(d, "employer.form_number"))
      }
    },
  ),
  {
    set block(spacing: gap.header)
    set text(overhang: false)
    context {
      let most = if d.employer.name != "" { calc.max(size.small, fitted(employer-lines.first().at(1))) } else { size.body }
      employer-lines.map(((field, body)) => header-line(field, body, most: most)).join()
    }
  },
)

// Two lines of instructions break where they come out even, so no word stands alone under the first.
#if d.employer.instructions != "" {
  v(gap.instructions)
  let words = qm.ink(d, "employer.instructions")
  context {
    let tall(width) = measure(block(width: width, words)).height
    let two = measure[x \ x].height + 0.5pt
    let width = frame
    if tall(frame) > measure[x].height + 0.5pt and tall(frame) <= two {
      let low = 0mm
      while width - low > 0.5mm {
        let middle = (low + width) / 2
        if tall(middle) <= two { width = middle } else { low = middle }
      }
    }
    block(width: width, words)
    if tall(frame) > two {
      qm.warn("employer.instructions", "These instructions run past two lines. Shorten them to fit.")
    }
  }
}

// 1. The employee

#section(1)[About you]
#indented(grid(
  columns: widths.employee,
  column-gutter: gutter,
  ..(([Full name], "name"), ([Employee ID], "employee_id"), ([Department], "department")).map(((words, key)) => {
    space(words, value: qm.ink(d.employee, key), field: "employee." + key)
  }),
))
#warn-script("employee.name", d.employee.name)

// 2. What the form does

#section(2, inline: true, answer: qm.region("action", choices(
  option(action == "start")[Start direct deposit],
  option(action == "change")[Change my accounts],
  option(stopping)[Stop direct deposit],
)))[What you want to do]

#let live = range(rows.len()).filter(i => filled(rows.at(i)))
#if live.len() > 0 {
  if action == "" {
    qm.warn("action", "Choose whether this form starts, changes or stops direct deposit.")
  } else if stopping {
    qm.warn("action", "A stop form prints no accounts. Remove them, or choose start or change.")
  }
}
#if (action == "start" or action == "change") and d.verification == "" {
  qm.warn("verification", "Choose your proof of the numbers, a voided check or a letter from your bank, so payroll can check them.")
}

// 3. The accounts

#let micr(kind) = box(width: 3.2mm, height: 3.4mm, baseline: 0pt, {
  let bar(x, y, w, h) = place(dx: x, dy: y, rect(width: w, height: h, fill: black, stroke: none))
  if kind == "transit" {
    bar(0.3mm, 0pt, 0.8mm, 3.4mm)
    bar(1.9mm, 0pt, 1mm, 1mm)
    bar(1.9mm, 2.4mm, 1mm, 1mm)
  } else {
    bar(0.2mm, 0pt, 0.7mm, 2.3mm)
    bar(1.3mm, 0pt, 0.7mm, 2.3mm)
    bar(2.3mm, 2.4mm, 0.9mm, 1mm)
  }
})

#let key = {
  let digits(n) = grid(columns: (cell,) * n, align: center, ..range(n).map(_ => text(size: size.value, top-edge: "cap-height", bottom-edge: "baseline", "0")))
  let bracket(x, width, words, align-to: left) = {
    place(dx: x, line(length: 1.2mm, angle: 90deg, stroke: rule))
    place(dx: x, dy: 1.2mm, line(length: width, stroke: rule))
    place(dx: x + width, line(length: 1.2mm, angle: 90deg, stroke: rule))
    let room = key-label-room
    place(dx: if align-to == left { x } else { x + width - room }, dy: 2.2mm, box(width: room, align(align-to, text(size: size.small, words))))
  }
  let account-at = hang + 9 * cell + gutter
  let check-at = frame - widths.panel-bottom.at(2)
  pdf.artifact(block(width: frame, height: key-height.edge, fill: tint, radius: (bottom: 1.6mm), {
    let row = 1.8mm
    place(dx: 1.4mm, dy: row, micr("transit"))
    place(dx: hang, dy: row + 0.5mm, digits(routing-cells))
    place(dx: hang + 9 * cell + 1.6mm, dy: row, micr("transit"))
    place(dx: account-at, dy: row + 0.5mm, digits(10))
    place(dx: account-at + 10 * cell + 0.8mm, dy: row, micr("on-us"))
    place(dx: check-at, dy: row + 0.5mm, digits(4))
  }))
  v(0.8mm)
  block(width: frame, height: key-height.labels, {
    bracket(hang, 9 * cell)[Routing number (9 digits)]
    bracket(account-at, 10 * cell)[Account number]
    bracket(check-at, 4 * cell, align-to: right)[Check number: do not copy]
  })
}

#let panel(letter, row) = {
  let path = if row == none { none } else { row.at("$path") }
  let typed = row != none and filled(row)
  let value(key) = if row == none { none } else { qm.ink(row, key) }
  let kind = if typed { row.deposit } else { "" }
  let shown-figure(key, print) = if typed and kind == key and row.figure != 0 { print(row.figure) }
  let claim(key, body) = if path == none { body } else { qm.region(path + key, body) }
  let routing = if row == none { "" } else { compact(row.routing, routing-separators) }
  let account = if row == none { "" } else { compact(row.account_number, account-separators) }
  let type = if typed { row.account_type } else { "" }

  let deposit = {
    label[Deposit (tick one)]
    v(gap.label)
    claim("deposit", grid(
      columns: (auto, 1fr, auto, 1.2mm, 30mm, 1fr, auto, 18mm, 1.2mm, auto),
      rows: space-height,
      align: left + horizon,
      stroke: (x, y) => if x in (4, 7) { rule },
      option(kind == "rest")[The rest],
      [],
      option(kind == "amount")[\$],
      [],
      claim("figure", write-on(stroke: none, shown-figure("amount", x => money-kit.money(x, symbol: false)))),
      [],
      option(kind == "percent")[],
      claim("figure", write-on(stroke: none, shown-figure("percent", money-kit.quantity))),
      [],
      claim("figure", [%]),
    ))
  }

  block(breakable: false, grid(
    columns: (hang, measure-width),
    text(size: size.head, weight: weight.strong, letter),
    {
      grid(
        columns: widths.panel-top,
        column-gutter: gutter,
        space([Bank or credit union], value: value("bank_name"), field: if path != none { path + "bank_name" }),
        deposit,
      )
      v(gap.inside)
      grid(
        columns: widths.panel-bottom,
        column-gutter: gutter,
        {
          label[Routing number]
          v(gap.label)
          claim("routing", comb(routing.clusters(), routing-cells))
        },
        {
          label[Account number]
          v(gap.label)
          claim("account_number", comb(account.clusters(), account-cells))
        },
        {
          label[Account type]
          v(gap.label)
          claim("account_type", grid(
            rows: (tick-size, comb-height - 2 * tick-size, tick-size),
            align: left + horizon,
            option(type == "checking")[Checking],
            [],
            option(type == "savings")[Savings],
          ))
        },
      )
    },
  ))
}

#if not stopping {
  section(3, answer: if action == "" [If you tick Stop, skip to section 5.])[Your accounts]
  indented[Up to three, paid in order: fixed amounts and percentages of net pay first, then the rest. On a check:]
  v(gap.inside)
  key
  let slots = if rows.len() > 0 { rows } else { (none, none, none) }
  for (i, row) in slots.enumerate() {
    v(space-of("panel"))
    panel(("A", "B", "C").at(i), row)
  }
}

// What the split and the numbers say

#if not stopping {
  for i in range(rows.len()).filter(i => i not in live) {
    qm.warn("accounts." + str(i), "This account is empty, so it prints as boxes to fill in by hand. Remove it if you meant no account here.")
  }
  for i in live {
    let row = rows.at(i)
    let path = "accounts." + str(i) + "."
    let routing = compact(row.routing, routing-separators)
    let account = compact(row.account_number, account-separators)
    warn-script(path + "bank_name", row.bank_name)
    if routing != "" {
      let problem = routing-problem(routing)
      if problem != none { qm.warn(path + "routing", problem) }
    }
    if account != "" {
      let problem = account-problem(account)
      if problem != none { qm.warn(path + "account_number", problem) }
    }
    if routing == "" {
      qm.warn(path + "routing", "This account has no routing number. Type it, or write it in by hand before signing.")
    }
    if account == "" {
      qm.warn(path + "account_number", "This account has no account number. Type it, or write it in by hand before signing.")
    }
    if (routing != "" or account != "") and row.account_type == "" {
      qm.warn(path + "account_type", "Choose checking or savings for this account.")
    }
    if row.deposit in ("amount", "percent") and row.figure == 0 {
      qm.warn(path + "figure", "A deposit of 0 sends nothing. Remove the account or enter a figure.")
    } else if row.deposit == "rest" and row.figure != 0 {
      qm.warn(path + "figure", "The account that takes the rest needs no figure. Set it to 0, or choose amount or percent.")
    } else if calc.abs(row.figure - calc.round(row.figure, digits: 2)) > 0.000001 {
      qm.warn(path + "figure", if row.deposit == "amount" {
        "An amount is in dollars and cents, so this prints as " + money-kit.money(row.figure, symbol: false) + ". Round it to the cent."
      } else {
        "A percentage takes at most two decimal places. Round it, and check that the split still adds up."
      })
    }
    for j in live.filter(j => j < i) {
      let other = rows.at(j)
      if account != "" and routing == compact(other.routing, routing-separators) and account == compact(other.account_number, account-separators) {
        qm.warn(path + "account_number", "This account is already listed above. Remove one of them, or check the numbers.")
      }
    }
  }

  let rests = live.filter(i => rows.at(i).deposit == "rest")
  let shares = live.filter(i => rows.at(i).deposit == "percent")
  let amounts = live.filter(i => rows.at(i).deposit == "amount")
  let total = calc.round(shares.map(i => rows.at(i).figure).sum(default: 0), digits: 4)
  let at(i, key) = "accounts." + str(i) + "." + key
  let percent(x) = money-kit.percent(x)

  for i in rests.slice(calc.min(1, rests.len())) {
    qm.warn(at(i, "deposit"), "Another account already takes the rest of your pay. Choose an amount or a percentage for this one.")
  }
  if total > 100 {
    qm.warn(at(shares.last(), "figure"), "The percentages add up to " + percent(total) + ", more than all of your net pay. Lower them to 100% or less.")
  } else if total == 100 {
    for i in rests {
      qm.warn(at(i, "deposit"), "The percentages already make 100% of net pay, so nothing is left for this account. Lower a percentage, or remove this account.")
    }
    for i in amounts {
      qm.warn(at(i, "figure"), "The percentages already make 100% of net pay, so this amount cannot be paid. Lower a percentage or make one account take the rest.")
    }
  } else if live.len() > 0 and rests.len() == 0 {
    if shares.len() == 0 {
      qm.warn(at(live.last(), "deposit"), "No account takes the rest of your pay. Choose “The rest” for one account.")
    } else {
      qm.warn(at(shares.last(), "figure"), "The percentages add up to " + percent(total) + ", so the rest of your net pay has nowhere to go. " + if amounts.len() > 0 { "Choose “The rest” for one account." } else { "Make them add up to 100%, or choose “The rest” for one account." })
    }
  }
}

// 4. Proof of the numbers

#if not stopping {
  section(4, inline: true, answer: qm.region("verification", choices(
    option(d.verification == "voided_check")[A voided check],
    option(d.verification == "bank_letter")[A letter from my bank with both numbers],
  )))[Proof of the numbers]
}

// 5. Authorization and signature

// Two columns of even length, as a table of two cells so that Word keeps them side by side.
#let balanced(words, gutter: 6mm) = layout(region => {
  let column = (region.width - gutter) / 2
  let tall(body) = measure(block(width: column, body)).height
  let set-in(part) = part.map(word => [#word]).join(" ")
  let one = tall[x]
  let pitch = tall[x \ x] - one
  let lines = calc.round((tall(set-in(words)) - one) / pitch) + 1
  let room = one + (calc.ceil(lines / 2) - 1) * pitch + 0.5pt
  let (low, high) = (1, words.len())
  while low < high {
    let middle = calc.ceil((low + high) / 2)
    if tall(set-in(words.slice(0, middle))) <= room { low = middle } else { high = middle - 1 }
  }
  grid(columns: (column, column), column-gutter: gutter, set-in(words.slice(0, low)), set-in(words.slice(low)))
})

#let employer-named = if d.employer.name != "" [#qm.ink(d, "employer.name") (“my employer”)] else [my employer]

// A form whose choice is left to the pen carries both statements, each under the choice it belongs to.
#let condition(words) = text(weight: weight.name, words)
#let stop-words = "Please stop depositing my pay. I understand I will be paid by another method my employer offers, once payroll has had reasonable time to act on this form."

#section(if stopping { 3 } else { 5 })[Your authorization]
#indented({
  set par(leading: 5.4pt, spacing: gap.section)
  if stopping {
    block(width: stop-width, stop-words)
  } else {
    let words(text) = text.split(" ")
    let deposit-words = ("I", "authorize", employer-named) + words("to deposit my net pay into the account or accounts on this form, in the amounts I have set out. If a deposit is made in error, I authorize my employer to correct it by a reversing entry for no more than the amount deposited in error, and I authorize my bank to accept these entries. This replaces any earlier direct deposit instructions I have given and stays in effect until my employer receives a new form or written notice from me and has had reasonable time to act on it. I may choose any bank or credit union.")
    balanced(if action == "" {
      (condition[If you tick Start or Change:],) + deposit-words + ([#parbreak()#condition[If you tick Stop:]],) + words(stop-words)
    } else { deposit-words })
  }
})

#v(space-of("signature"))
// The empty row keeps the payroll band clear of the signature row in Word, which drops the spacing after it.
#indented(grid(
  columns: widths.signature,
  rows: (auto, gap.section),
  column-gutter: gutter,
  space([Signature], height: signature-height),
  space([Print name], value: qm.ink(d, "employee.name"), height: signature-height, field: "employee.name"),
  space([Date], height: signature-height),
  [], [], [],
))

// For payroll

#v(1fr)
#let office-space(words) = block(width: 100%, height: space-height, stroke: rule, fill: white, inset: office.inset, align(left + top, text(size: size.small, words)))
#block(width: frame, fill: tint, inset: office.band, breakable: false, grid(
  columns: (office.label,) + (1fr,) * 4,
  column-gutter: office.gutter,
  align: left + horizon,
  text(size: size.small, weight: weight.name, fill: ink, stack(spacing: 1.4mm, [For payroll], [use only])),
  ..([Received], [Entered by], [Prenote sent], [Effective]).map(office-space),
))

]

#context {
  let tall(unit) = measure(block(width: frame, form(unit))).height
  let least = tall(0mm)
  let shares = (tall(1mm) - least) / 1mm + share.foot
  form(calc.max(0pt, calc.min((page.height - 2 * margin - least) / shares, share.most)))
}

#context if here().page() > 1 {
  qm.warn("accounts", "This form runs past one page. Shorten the instructions or the longest entries.")
}
