#import "@local/quillmark-helper:0.2.0" as qm

#let d = qm.data
#let a4 = d.paper == "a4"

#let face = "Alegreya Sans"
#let ink = black
#let rule = luma(115)
#let quiet = luma(70)
#let accent = rgb("#7A2E2A")
#let hair = 0.5pt
#let size = (label: 7.5pt, text: 9.5pt, section: 8.5pt, score: 11pt, figure: 18pt, stat: 20pt, ability: 30pt, name: 40pt, least-name: 18pt)
#let pitch = 12.5pt
#let margin = 12.7mm
#let foot = 9mm
#let tick-size = 4.5mm
#let mark-size = 3mm
#let tick-gap = 1.5mm
#let row-h = 6mm
#let write-h = 7.5mm
#let gap = 4mm
#let side = 62mm
#let stat = (width: 29mm, height: 15mm)
#let score-tab = (width: 8.5mm, height: 6mm)
#let head-h = 5.5mm
#let continued-h = 5mm
#let card-gap = 3mm
#let card-lines = 5
#let notes-gutter = 6mm
#let portrait-size = (width: 56mm, height: 75mm)
#let token-size = 20mm
#let rows-cap = (
  attacks: 5,
  spells: if a4 { 21 } else { 18 },
  equipment: if a4 { 18 } else { 15 },
)
// Rows in each of the two equipment columns of a sheet with no spells.
#let bare-equipment = 12
#let middle-h = if a4 { 136mm } else { 118mm }

#let abilities = (
  (id: "strength", short: "Str"),
  (id: "dexterity", short: "Dex"),
  (id: "constitution", short: "Con"),
  (id: "intelligence", short: "Int"),
  (id: "wisdom", short: "Wis"),
  (id: "charisma", short: "Cha"),
)
#let ability-name = (
  strength: "Strength", dexterity: "Dexterity", constitution: "Constitution",
  intelligence: "Intelligence", wisdom: "Wisdom", charisma: "Charisma",
)
#let skill-ability = (
  acrobatics: "dexterity", animal_handling: "wisdom", arcana: "intelligence", athletics: "strength",
  deception: "charisma", history: "intelligence", insight: "wisdom", intimidation: "charisma",
  investigation: "intelligence", medicine: "wisdom", nature: "intelligence", perception: "wisdom",
  performance: "charisma", persuasion: "charisma", religion: "intelligence", sleight_of_hand: "dexterity",
  stealth: "dexterity", survival: "wisdom",
)
#let short-of = abilities.fold((:), (all, a) => all + ((a.id): a.short))
#let coins = (
  ("Copper", "CP"), ("Silver", "SP"), ("Electrum", "EP"), ("Gold", "GP"), ("Platinum", "PP"),
)
#let attribution = "This work includes material from the System Reference Document 5.2.1 (“SRD 5.2.1”) by Wizards of the Coast LLC, available at https://www.dndbeyond.com/srd. The SRD 5.2.1 is licensed under the Creative Commons Attribution 4.0 International License, available at https://creativecommons.org/licenses/by/4.0/legalcode."

// The arithmetic. A value is none until every input it needs is typed.
#let shown(value) = if d.pencil_totals { none } else { value }
#let modifier(id) = {
  let score = d.at(id)
  if score == none { none } else { calc.floor((score - 10) / 2) }
}
#let proficiency = if d.level == none { none } else { 2 + calc.floor((d.level - 1) / 4) }
#let with-proficiency(base, times) = {
  if base == none or (times > 0 and proficiency == none) { none } else if times == 0 { base } else { base + times * proficiency }
}
#let save-rows = qm.roster(d, "saving_throws")
#let skill-rows = qm.roster(d, "skills")
#let skill-times(row) = if not row.held { 0 } else if row.value.expertise { 2 } else { 1 }
#let skill-total(row) = with-proficiency(modifier(skill-ability.at(row.id)), skill-times(row))
#let save-total(row) = with-proficiency(modifier(row.id), if row.held { 1 } else { 0 })
#let perception = skill-total(skill-rows.find(row => row.id == "perception"))
#let passive = if perception == none { none } else { 10 + perception }
#let casting = if d.spellcasting_ability == "" { none } else { modifier(d.spellcasting_ability) }
#let spell-dc = with-proficiency(if casting == none { none } else { 8 + casting }, 1)
#let spell-attack = with-proficiency(casting, 1)
#let dice-typed = qm.str(d.hit_point_dice)
#let dice-count = (
  dice-typed
    .matches(regex("(\d*)\s*[dD]\s*\d+"))
    .map(m => if m.captures.at(0) == "" { 1 } else { int(m.captures.at(0)) })
    .sum(default: 0)
)

#let signed(n) = if n == none { none } else if n < 0 [−#(-n)] else [+#n]
#let figures(body) = text(number-type: "lining", number-width: "tabular", body)

#set document(
  title: if d.name != "" { qm.str(d.name) } else { "5e character sheet" },
  author: if d.player != "" { qm.str(d.player) } else { () },
)
#set text(font: face, size: size.text, lang: "en", fill: ink, number-type: "old-style", top-edge: 0.8em, bottom-edge: -0.2em)
#set par(leading: pitch - 1em, spacing: pitch - 1em)
#set page(paper: if a4 { "a4" } else { "us-letter" }, margin: margin)

// Capital labels take lining figures, which stand at cap height beside the letters.
#let label(body) = {
  set par(leading: 1.5pt)
  text(size: size.label, weight: "medium", tracking: 0.08em, number-type: "lining", upper(body))
}
// A region's title stands over the labels within it by weight, colour and a point of size.
#show heading.where(level: 2): it => block(above: 0pt, below: 1.3mm, sticky: true, text(size: size.section, weight: "extrabold", fill: accent, tracking: 0.08em, number-type: "lining", par(leading: 1.5pt, upper(it.body))))
#show heading.where(level: 1): it => block(above: 0pt, below: 0pt, it.body)

// The recurring device: a square box to tick.
#let tick(filled: false, side: tick-size) = box(
  width: side,
  height: side,
  stroke: hair + if filled { accent } else { rule },
  fill: if filled { accent } else { none },
)
#let ticks(count, per-row: 10, filled: 0) = {
  let rows = range(count).chunks(per-row)
  stack(spacing: tick-gap, ..rows.map(row => stack(dir: ltr, spacing: tick-gap, ..row.map(i => tick(filled: i < filled)))))
}

// Text of fixed room: set as large as fits between two sizes, warning only past the least.
// Past the least it stays on its one line, so it never climbs into the row above: given its
// typed string (plain) and how it is styled, it is cut at the last character that fits, with an
// ellipsis; without them it is clipped at the room's edge.
#let fitted(body, width, from, least, field, message, plain: none, style: it => it) = context {
  let sizes = range(int(from.pt() * 2), int(least.pt() * 2) - 1, step: -1).map(s => s * 0.5pt)
  let fits = sizes.filter(s => measure(text(size: s, body)).width <= width)
  if fits.len() == 0 {
    qm.warn(field, message)
    if plain != none and plain != "" {
      let parts = plain.clusters()
      let cut(n) = if n == 0 { "…" } else { parts.slice(0, n).join().trim(regex("[\\s,;:\\-–]+"), at: end) + "…" }
      let (low, high) = (0, parts.len())
      while low < high {
        let mid = calc.ceil((low + high) / 2)
        if measure(text(size: least, style(cut(mid)))).width <= width { low = mid } else { high = mid - 1 }
      }
      qm.region(field, text(size: least, style(cut(low))))
    } else {
      let natural = measure(text(size: least, body)).width
      box(width: width, clip: true, box(width: natural, text(size: least, body)))
    }
  } else {
    text(size: fits.first(), body)
  }
}

// A labelled field on a hairline, as the header and identity band set them.
#let entry(caption, field, width, value-size: size.text) = {
  let value = if field != none { qm.ink(d, field) }
  block(width: 100%, stroke: (bottom: hair + rule), inset: (bottom: 1.2mm), stack(
    spacing: 1.8mm,
    label(caption),
    box(height: 0.7 * value-size, width: 100%, text(top-edge: "cap-height", bottom-edge: "baseline", if value != none {
      let raw = d.at(field)
      let plain = if type(raw) == content or type(raw) == str { qm.str(raw) }
      figures(fitted(value, width, value-size, 7.5pt, field, "This is too long for its box on the sheet. Shorten it.", plain: plain))
    })),
  ))
}

// A box with a label over one large figure.
#let stat-box(caption, value, width: stat.width, height: stat.height, value-size: size.stat) = box(
  width: width,
  height: height,
  stroke: hair + rule,
  inset: (x: 2mm, top: 1.8mm, bottom: 1.5mm),
  grid(
    rows: (auto, 1fr),
    align: (_, y) => if y == 0 { top + left } else { bottom + left },
    label(caption),
    figures(text(size: value-size, weight: "bold", top-edge: "cap-height", bottom-edge: "baseline", [#value])),
  ),
)

#let ability-box(a) = {
  let score = d.at(a.id)
  let save = save-rows.find(row => row.id == a.id)
  box(width: 100%, height: 30mm, stroke: hair + rule, {
    block(inset: (x: 2mm, top: 1.8mm, bottom: 2.6mm), height: 22mm, width: 100%, grid(
      columns: (1fr, auto),
      rows: (auto, 1fr),
      align: (x, y) => if y == 0 { top + left } else if x == 0 { bottom + left } else { bottom + right },
      grid.cell(colspan: 2, label(ability-name.at(a.id))),
      qm.region(a.id, figures(text(size: size.ability, weight: "extrabold", top-edge: "cap-height", bottom-edge: "baseline", signed(shown(modifier(a.id)))))),
      box(
        width: score-tab.width,
        height: score-tab.height,
        radius: 1mm,
        fill: if score != none { accent } else { none },
        stroke: if score != none { none } else { hair + rule },
        align(center + horizon, figures(text(fill: white, weight: "bold", size: size.score, qm.ink(d, a.id)))),
      ),
    ))
    qm.region(save.path, block(
      width: 100%,
      height: 8mm,
      stroke: (top: hair + rule),
      inset: (x: 2mm),
      align(horizon, grid(
        columns: (auto, 1fr, auto),
        column-gutter: 1.5mm,
        align: horizon,
        tick(filled: save.held, side: mark-size),
        label[Save],
        figures(text(weight: "bold", signed(shown(save-total(save))))),
      )),
    ))
  })
}

// A key to the marks: each entry is its words and how many filled marks show it.
#let legend(..entries) = text(size: size.label, fill: quiet, entries.pos().map(((words, count)) => {
  box(stack(dir: ltr, spacing: 0.6mm, ..range(count).map(_ => box(baseline: 0.2mm, tick(filled: true, side: 2.2mm)))))
  h(1mm)
  words
}).join(h(3mm)))

// A row's cell: one line of lining figures, set smaller where it must be, then cut with an
// ellipsis past the least size, with a warning.
#let cell(row, key, base: size.text, weight: "regular") = {
  let style(it) = figures(text(weight: weight, it))
  let field = row.at("$path") + key
  layout(region => fitted(style(qm.ink(row, key)), region.width, base, 7pt, field, "This is too long for its column on the sheet. Shorten it.", plain: qm.str(row.at(key)), style: style))
}

#let ledger-row(cells, columns, height: row-h) = block(
  width: 100%,
  height: height,
  stroke: (bottom: hair + rule),
  above: 0pt,
  below: 0pt,
  align(bottom, pad(bottom: 1.2mm, grid(columns: columns, column-gutter: 1.5mm, align: bottom, ..cells))),
)

#let skill-line(row) = qm.region(row.path, ledger-row(
  (
    tick(filled: row.held, side: mark-size),
    tick(filled: row.held and row.value.expertise, side: mark-size),
    h(0.5mm) + text(weight: if row.held { "bold" } else { "regular" }, row.title),
    text(size: size.label, tracking: 0.08em, fill: quiet, upper(short-of.at(skill-ability.at(row.id)))),
    align(right, figures(text(weight: if row.held { "bold" } else { "regular" }, signed(shown(skill-total(row)))))),
  ),
  (mark-size, mark-size, 1fr, 7mm, 8mm),
))

#let skills = {
  heading(level: 2)[Skills]
  place(top + right, dy: -0.2mm, legend(([proficient], 1), ([expertise], 2)))
  grid(
    columns: (1fr, 1fr),
    column-gutter: 6mm,
    ..skill-rows.chunks(9).map(half => stack(..half.map(skill-line))),
  )
}

// The foot of an area whose rest prints after page 2, under the heading labelled so.
#let turn-line(rest) = context {
  let headings = query(rest)
  text(style: "italic")[Continued on page #if headings.len() > 0 { headings.first().location().page() }]
}

#let head-row(..cells, columns: none) = ledger-row(cells.pos().map(c => label(c)), columns, height: 4.5mm)

#let attacks = {
  let columns = (1fr, 13mm, 37mm, 26mm)
  let rows = d.attacks.slice(0, calc.min(d.attacks.len(), rows-cap.attacks))
  heading(level: 2)[Weapons and attacks]
  head-row([Name], [Attack], [Damage], [Notes], columns: columns)
  for row in rows {
    ledger-row((
      cell(row, "name", weight: "bold"),
      cell(row, "attack_bonus"),
      cell(row, "damage"),
      cell(row, "notes", base: 8.5pt),
    ), columns)
  }
  for _ in range(rows-cap.attacks - rows.len()) { ledger-row((), columns) }
}

#let features = (
  d
    .at("$cards", default: ())
    .filter(c => c.at("$kind") == "feature")
    .filter(c => c.at("$title") != "" or c.at("$body", default: "") != "")
)

#let card-inset = (x: 2.2mm, top: 2mm, bottom: 2.2mm)

#let feature-card(c, width, height: auto) = block(width: width, height: height, breakable: false, stroke: hair + rule, inset: card-inset, above: 0pt, below: 0pt, {
  let body = c.at("$body", default: "")
  grid(
    columns: (1fr, auto),
    column-gutter: 2mm,
    align: (left + bottom, right + bottom),
    // A name wraps between its words; a word too long for the card is set smaller, then cut.
    layout(region => {
      let bold(it) = text(weight: "bold", it)
      let widest = calc.max(0pt, ..qm.str(c.at("$title")).split(" ").map(w => measure(bold(w)).width))
      if widest <= region.width { bold(qm.ink(c, "$title")) } else {
        fitted(bold(qm.ink(c, "$title")), region.width, size.text, 7pt, c.at("$path") + "$title", "A word of this name is too long for the card. Shorten it, or break it with a space.", plain: qm.str(c.at("$title")), style: bold)
      }
    }),
    if c.recharge != "" { text(size: size.label, tracking: 0.08em, fill: quiet, upper(qm.ink(c, "recharge"))) },
  )
  if c.uses != none {
    v(1.5mm)
    qm.region(c.at("$path") + "uses", ticks(c.uses, per-row: 5))
  }
  if body != "" {
    v(1.4mm)
    qm.region(c.at("$path") + "$body", block(above: 0pt, below: 0pt, {
      set par(justify: false)
      body
    }))
  }
})

#let warn-long(c, width) = context {
  let body = c.at("$body", default: "")
  if body != "" and measure(block(width: width - card-inset.x * 2, body)).height > card-lines * pitch + 1pt {
    qm.warn(c.at("$path") + "$body", "This feature runs past five lines. It prints in full, but takes room from the other cards; shorten it if you can.")
  }
}

#let empty-card(width, height) = block(width: width, height: height, stroke: hair + rule, inset: card-inset, above: 0pt, below: 0pt, {
  let lines = calc.max(0, calc.floor((height - 9mm) / write-h))
  block(width: 100%, height: 5mm, stroke: (bottom: hair + rule))
  for _ in range(lines) { block(width: 100%, height: write-h, stroke: (bottom: hair + rule), above: 0pt, below: 0pt) }
})

// The least empty card: its name line and a little room to write under it.
#let least-card = 15mm
#let pad-cards(width, room) = {
  let least = least-card
  let count = calc.floor((room + card-gap) / (least + card-gap))
  if count > 0 {
    let height = (room - (count - 1) * card-gap) / count
    stack(spacing: card-gap, ..range(count).map(_ => empty-card(width, height)))
  }
}

// Fills the front's two columns in order and hands back the cards that miss them.
#let place-features(width, height) = {
  let columns = ((), ())
  let used = (0pt, 0pt)
  let column = 0
  let rest = ()
  for c in features {
    let h = measure(feature-card(c, width)).height
    let need(i) = if columns.at(i).len() == 0 { h } else { h + card-gap }
    if column == 0 and used.at(0) + need(0) > height { column = 1 }
    if rest.len() == 0 and used.at(column) + need(column) <= height {
      used.at(column) += need(column)
      columns.at(column).push(c)
    } else {
      rest.push(c)
    }
  }
  (columns: columns, used: used, rest: rest)
}

#let feature-area = layout(region => block(height: region.height, {
  heading(level: 2)[Features and traits]
  let width = (region.width - 6mm) / 2
  let height = region.height - head-h
  let laid = place-features(width, height - continued-h)
  let laid = if laid.rest.len() == 0 { place-features(width, height) } else { laid }
  let continued = laid.rest.len() > 0
  grid(
    columns: (width, width),
    column-gutter: 6mm,
    ..range(2).map(i => {
      let placed = laid.columns.at(i)
      let room = height - laid.used.at(i) - (if placed.len() > 0 { card-gap } else { 0pt }) - (if continued and i == 1 { continued-h } else { 0pt })
      // Too little room for an empty card: the column's last card takes it, so no hole is left.
      let stretch = placed.len() > 0 and room < least-card
      stack(spacing: card-gap, ..placed.enumerate().map(((n, c)) => {
        if stretch and n == placed.len() - 1 {
          feature-card(c, width, height: measure(feature-card(c, width)).height + calc.max(0pt, room + card-gap))
        } else {
          feature-card(c, width)
        }
      }))
      if not stretch {
        v(if placed.len() > 0 { card-gap } else { 0pt }, weak: true)
        pad-cards(width, room)
      }
    }),
  )
  if continued {
    place(bottom + right, turn-line(<more-features>))
  }
  for c in features { warn-long(c, width) }
  [#metadata(laid.rest) <features-rest>]
}))

#let stats = grid(
  columns: (stat.width, stat.width),
  column-gutter: side - 2 * stat.width,
  row-gutter: 3mm,
  qm.region("armor_class", stat-box([Armor class], qm.ink(d, "armor_class"))),
  qm.region("dexterity", stat-box([Initiative], signed(shown(modifier("dexterity"))))),
  qm.region("speed", stat-box([Speed], if d.speed != none [#qm.ink(d, "speed") #text(size: size.text, weight: "regular")[ft]])),
  qm.region("level", stat-box([Proficiency bonus], signed(shown(proficiency)))),
  qm.region("skills.perception", stat-box([Passive Perception], shown(passive))),
  qm.region("hit_point_maximum", stat-box([Hit point maximum], qm.ink(d, "hit_point_maximum"))),
)

#let hit-points = grid(
  columns: (stat.width, stat.width),
  column-gutter: side - 2 * stat.width,
  stat-box([Current hit~points], none, height: 18mm),
  stat-box([Temporary hit~points], none, height: 18mm),
)

#let hit-dice = {
  if d.level != none and dice-count > 0 and dice-count != d.level {
    qm.warn("hit_point_dice", "These dice add up to " + str(dice-count) + ", but the level is " + str(d.level) + ". A character has one Hit Point Die for each level.")
  }
  grid(
    columns: (1fr, auto),
    align: (left + bottom, right + bottom),
    heading(level: 2)[Hit point dice],
    figures(text(weight: "bold", qm.ink(d, "hit_point_dice"))),
  )
  if d.level != none {
    qm.region("level", ticks(d.level))
  } else {
    grid(
      columns: (1fr, 1fr),
      column-gutter: gap,
      ..([Dice], [Spent]).map(caption => block(width: 100%, height: 8mm, stroke: (bottom: hair + rule), align(bottom, pad(bottom: 1.2mm, label(caption))))),
    )
  }
}

#let death-saves = grid(
  columns: (1fr, auto),
  column-gutter: 4mm,
  {
    heading(level: 2)[Death saves]
    grid(
      columns: (auto, auto),
      column-gutter: 3mm,
      row-gutter: 2mm,
      align: horizon,
      label[Successes], ticks(3),
      label[Failures], ticks(3),
    )
  },
  {
    block(width: 22mm, heading(level: 2)[Heroic inspiration])
    tick(side: 8mm)
  },
)

#let training = layout(region => {
  heading(level: 2)[Training and languages]
  let height = region.height - head-h
  let body = d.training_and_languages
  if body == "" {
    for _ in range(calc.floor(height / write-h)) {
      block(width: 100%, height: write-h, stroke: (bottom: hair + rule), above: 0pt, below: 0pt)
    }
  } else {
    let ruled = {
      set par(leading: row-h - 1em, spacing: row-h - 1em)
      body
    }
    let tall = measure(block(width: region.width, ruled)).height
    let set-body = if tall + 1.2mm <= height { ruled } else { body }
    if measure(block(width: region.width, set-body)).height > height {
      qm.warn("training_and_languages", "This is too long for its lines on the sheet. Shorten it.")
    }
    block(height: height, width: 100%, clip: true, {
      if set-body == ruled {
        for _ in range(calc.floor(height / row-h)) {
          block(width: 100%, height: row-h, stroke: (bottom: hair + rule), above: 0pt, below: 0pt)
        }
        place(top + left, dy: row-h - 1.2mm - 0.8em, qm.region("training_and_languages", set-body))
      } else {
        qm.region("training_and_languages", set-body)
      }
    })
  }
})

// The portrait's square token beside the name, as a miniature marks the character at the table.
// It is cut close about the head, which stands a little above the middle of a portrait.
#let token-zoom = 1.35
#let token = {
  let width = token-size * token-zoom
  let height = width * (portrait-size.height / portrait-size.width)
  let picture = qm.image(d, "portrait", width: width, height: height, fit: "cover")
  if picture != none {
    box(width: token-size, height: token-size, clip: true, place(dx: (token-size - width) / 2, dy: token-size / 2 - 0.43 * height, picture))
  }
}

// Page 1: who the character is, what they can do, and how they hold up.
#page(footer: context align(right, text(size: size.label, fill: quiet, figures[Page 1 of #counter(page).final().first()])))[
  #block(height: 100%, spacing: 0pt, grid(
    rows: (auto, auto, auto, 1fr),
    row-gutter: gap,
    grid(
      columns: if token != none { (token-size, 1fr, 60mm) } else { (1fr, 60mm) },
      column-gutter: gap,
      ..if token != none { (qm.region("portrait", block(stroke: hair + rule, token)),) },
      layout(region => block(width: 100%, height: 20mm, stroke: (bottom: hair + rule), inset: (bottom: 1.4mm), {
        if d.name != "" {
          place(top + left, label[Character name])
          let name = qm.ink(d, "name")
          let fits = (
            range(int(size.name.pt()), int(size.least-name.pt()) - 1, step: -1)
              .map(n => n * 1pt)
              .filter(n => measure(text(size: n, weight: "extrabold", name)).width <= region.width)
          )
          let widest = calc.max(..qm.str(d.name).split(" ").map(w => measure(text(size: size.least-name, weight: "extrabold", w)).width))
          let wrapped = if widest > region.width { size.least-name * (region.width / widest) } else { size.least-name }
          if fits.len() == 0 and widest > region.width {
            qm.warn("name", "One word of this name is too long for the line, so the name prints smaller. Shorten it, or break it with a space or hyphen.")
          } else if fits.len() == 0 {
            qm.warn("name", "This name is too long for one line at full size, so it wraps to a second line. Shorten it to keep it on one.")
          }
          place(bottom + left, block(width: region.width, {
            set par(leading: 0.2em)
            heading(level: 1, text(size: fits.at(0, default: wrapped), weight: "extrabold", name))
          }))
        } else {
          place(top + left, heading(level: 1, text(size: size.label, weight: "medium", tracking: 0.08em)[CHARACTER NAME]))
        }
      })),
      block(height: 20mm, grid(rows: (1fr, auto), align: (_, y) => if y == 0 { top } else { bottom }, entry([Player], "player", 60mm), entry([Experience points], none, 60mm))),
    ),
    grid(
      columns: (44fr, 12mm, 34fr, 32mm, 32mm, 26mm),
      column-gutter: 2mm,
      layout(cell => entry([Class], "class", cell.width)),
      qm.region("level", entry([Level], "level", 10mm)),
      layout(cell => entry([Subclass], "subclass", cell.width)),
      entry([Species], "species", 30mm),
      entry([Background], "background", 30mm),
      entry([Alignment], "alignment", 24mm),
    ),
    grid(columns: (1fr,) * 6, column-gutter: 2mm, ..abilities.map(ability-box)),
    grid(
      columns: (1fr, side),
      column-gutter: 6mm,
      grid(
        rows: (59mm, 40mm, 1fr),
        row-gutter: gap,
        skills,
        attacks,
        feature-area,
      ),
      grid(
        rows: (auto, auto, auto, auto, 1fr),
        row-gutter: gap,
        stats,
        hit-points,
        hit-dice,
        death-saves,
        training,
      ),
    ),
  ))
]

// Page 2 and after: magic, gear and the character's story.
#set page(
  margin: (x: margin, top: margin, bottom: margin + foot),
  footer-descent: 3mm,
  footer: context {
    let at = here().page()
    let total = counter(page).final().first()
    set text(size: size.label, fill: quiet)
    if at == 2 {
      par(leading: 2.2pt, {
        attribution.split(" ").map(w => if w.starts-with("http") { box(w) } else { w }).join(" ")
        h(1fr)
        h(6mm)
        figures[Page 2 of #total]
      })
    } else {
      align(right, figures[#if d.name != "" { qm.str(d.name) + " · " }Page #at of #total])
    }
  },
)

#let spell-boxes = {
  heading(level: 2)[Spellcasting]
  grid(
    columns: (stat.width,) * 3 + (1fr,),
    column-gutter: gap,
    align: (left, left, left, left + bottom),
    qm.region("spellcasting_ability", stat-box([Ability], if d.spellcasting_ability != "" {
      text(weight: "bold", ability-name.at(d.spellcasting_ability))
    }, height: 12mm, value-size: 12pt)),
    qm.region("spellcasting_ability", stat-box([Spell save DC], shown(spell-dc), height: 12mm, value-size: size.figure)),
    qm.region("spellcasting_ability", stat-box([Attack bonus], signed(shown(spell-attack)), height: 12mm, value-size: size.figure)),
    pad(left: 2mm, bottom: -0.4mm, grid(
      columns: (auto, 1fr),
      align: (left + bottom, right + bottom),
      heading(level: 2)[Spell slots],
      text(size: size.label, fill: quiet, style: "italic")[Tick one for each slot you spend],
    )),
  )
}

#let slot-cells = {
  let levels = range(1, 10)
  let counts = levels.map(l => d.spell_slots.at("level_" + str(l)))
  let any = counts.any(c => c != none)
  grid(
    columns: (1fr,) * 9,
    stroke: (x, y) => (left: if x > 0 { hair + rule }, top: hair + rule, bottom: hair + rule),
    inset: (x: 1.6mm, y: 1.6mm),
    ..levels.map(l => {
      let count = counts.at(l - 1)
      qm.region("spell_slots.level_" + str(l), {
        grid(
          columns: (1fr, auto),
          align: (left + bottom, right + bottom),
          label[Level #l],
          figures(text(weight: "bold", if count != none and count > 0 { str(count) } else if count == 0 or any [–] else { box(width: 4mm, height: 0.8em, stroke: (bottom: hair + rule)) })),
        )
        v(1.6mm)
        let n = if count == none and not any { 4 } else if count == none { 0 } else { count }
        box(height: 2 * tick-size + tick-gap, ticks(n, per-row: 2))
      })
    }),
  )
}

// A list longer than page 2 holds gives its last line to the turn, and the rest follows on page 3.
#let spells = d.spells.sorted(key: s => if s.level == none { 10 } else { s.level })
#let spells-turn = spells.len() > rows-cap.spells
#let spells-front = if spells-turn { rows-cap.spells - 1 } else { spells.len() }

#let spell-rows(rows, blanks, notes) = {
  let columns = (mark-size, 6mm, 1fr, notes)
  ledger-row(([], label[Lvl], label[Spell], label[Notes]), columns, height: 4.5mm)
  for row in rows {
    let path = row.at("$path")
    ledger-row((
      // A cantrip is always ready, so its row has no box to tick, and nothing there to click.
      if row.level != 0 { qm.region(path + "prepared", tick(filled: row.prepared, side: mark-size)) },
      qm.region(path + "level", figures(if row.level == 0 [C] else if row.level != none [#row.level])),
      cell(row, "name", weight: "bold"),
      cell(row, "notes", base: 8.5pt),
    ), columns)
  }
  for _ in range(blanks) { ledger-row((tick(side: mark-size),), columns) }
}

#let spell-heading(title) = {
  title
  place(top + right, dy: -0.2mm, legend(([prepared], 1)))
}

#let spell-list = {
  spell-heading(heading(level: 2)[Spells])
  spell-rows(spells.slice(0, spells-front), if spells-turn { 0 } else { rows-cap.spells - spells-front }, 46mm)
  if spells-turn { block(width: 100%, height: row-h, above: 0pt, below: 0pt, align(bottom + right, pad(bottom: 1.2mm, turn-line(<more-spells>)))) }
}

#let coin-boxes(named: false) = {
  heading(level: 2)[Coins]
  let captions = coins.map(((name, code)) => if named [#name (#code)] else [#code])
  grid(
    columns: (1fr,) * coins.len(),
    stroke: hair + rule,
    inset: (x: 1.8mm, y: 1.8mm),
    ..captions.map(caption => box(height: 8.4mm, label(caption))),
  )
}

#let equipment-columns = (1fr, 10mm)
#let equipment-head = grid(columns: (1fr, auto), heading(level: 2)[Equipment], label[Qty])
#let equipment-row(row) = ledger-row((
  cell(row, "item"),
  if row.quantity != none {
    let quantity = row.quantity
    let count = if type(quantity) == float and quantity == calc.round(quantity) { str(int(quantity)) } else { str(quantity) }
    let field = row.at("$path") + "quantity"
    align(right, qm.region(field, layout(region => fitted(figures(count), region.width, size.text, 7pt, field, "This number is too large for its column on the sheet. The column holds four figures."))))
  },
), equipment-columns)
#let equipment-lines(count) = {
  let rows = d.equipment.slice(0, calc.min(d.equipment.len(), count))
  rows.map(equipment-row) + range(count - rows.len()).map(_ => ledger-row((), equipment-columns))
}

#let notes-body = d.at("$body", default: "")
#let portrait = qm.image(d, "portrait", width: portrait-size.width, height: portrait-size.height, fit: "cover")

// A character with a class who casts nothing has no use for slots and spell rows, so the gear
// and the notes take their room. A sheet with no class yet may still become a caster's.
#let casts = (
  d.spellcasting_ability != ""
    or spells.len() > 0
    or range(1, 10).any(l => d.spell_slots.at("level_" + str(l)) not in (none, 0))
    or d.class == ""
)

#if casts {
  block(spacing: 0pt, {
    spell-boxes
    v(1.5mm)
    slot-cells
  })
  v(gap)
  block(height: middle-h, spacing: 0pt, grid(
    columns: (1fr, side),
    column-gutter: 6mm,
    spell-list,
    {
      coin-boxes()
      v(gap)
      equipment-head
      stack(..equipment-lines(rows-cap.equipment))
    },
  ))
} else {
  block(spacing: 0pt, coin-boxes(named: true))
  v(gap)
  block(spacing: 0pt, {
    let lines = equipment-lines(2 * bare-equipment)
    grid(
      columns: (1fr, 1fr),
      column-gutter: notes-gutter,
      equipment-head, align(right, label[Qty]),
      stack(..lines.slice(0, bare-equipment)), stack(..lines.slice(bare-equipment)),
    )
  })
}
#v(gap)
// Notes split where page 2 ends, between paragraphs or, failing that, between words, so each
// page sets its own columns: beside the portrait on page 2, the full width after it. The same
// split makes the two columns, so the height of each column is known.
// The pieces of a word between the line breaks it allows: after a hyphen, dash or slash that a
// letter follows, as in "fenmouth-canal" or "catalogue/Odile".
#let unbroken(word) = {
  let parts = word.clusters()
  let pieces = ("",)
  for (i, c) in parts.enumerate() {
    pieces.last() += c
    if c in ("-", "/", "–", "—") and i + 1 < parts.len() and parts.at(i + 1).match(regex("^\p{L}")) != none { pieces.push("") }
  }
  pieces
}
// A word or address with a piece wider than the line it sits on prints as large as lets that
// piece fit, every character kept and no break added, and the notes warn. Words shorter than 14
// characters fit any column at full size.
#let fit-word(width) = it => context {
  let width = width.to-absolute()
  let pieces = unbroken(it.text)
  let widest(s) = calc.max(..pieces.map(p => measure(text(size: s, p)).width))
  let natural = widest(text.size)
  if natural <= width { return it }
  let word = it.text.trim(regex("[.,;:!?)”’]+"), at: end)
  qm.warn("$body", "“" + word + "” is wider than a column of the notes, so it prints smaller to fit. Shorten it, or put a space in it where it may break.")
  let s = text.size * (width / natural)
  while widest(s) > width and s > 1pt { s -= 0.25pt }
  text(size: s, it)
}
#let long-word = regex("\S{14,}")
// A list's or a quote's lines are narrower than the column by their indent. A list's words are
// fitted to a list nested one deep, since a rule cannot know how deep it is.
#let marker-width(marker) = {
  let marks = if type(marker) == array { marker } else if type(marker) == function { (marker(1), marker(2)) } else { (marker,) }
  calc.max(..marks.map(m => measure(m).width))
}
#let notes-style(body, width) = {
  set par(justify: false, spacing: pitch - 1em + 4pt)
  show long-word: fit-word(width)
  show list: it => context {
    show long-word: fit-word(width - 2 * (list.indent + list.body-indent + marker-width(list.marker)))
    it
  }
  show enum: it => context {
    let number = if type(enum.numbering) == str { numbering(enum.numbering, it.children.len() + 9) } else { "00." }
    show long-word: fit-word(width - 2 * (enum.indent + enum.body-indent + measure(number).width))
    it
  }
  show quote.where(block: true): it => {
    show long-word: fit-word(width - 2em)
    it
  }
  body
}
#let paragraphs(body) = {
  let kids = if body.has("children") { body.children } else { (body,) }
  let found = ((),)
  for kid in kids {
    if kid.func() == parbreak { found.push(()) } else { found.last().push(kid) }
  }
  found.filter(p => p.any(kid => kid != [ ]))
}
#let words(pieces) = (
  pieces
    .map(kid => if kid.func() == text { kid.text.split(" ").map(w => (text(w),)).intersperse(([ ],)).flatten() } else { (kid,) })
    .flatten()
)
#let joined(paras) = paras.map(p => p.join()).join(parbreak())
#let tall-of(body, width) = if body == none { 0pt } else { measure(block(width: width, notes-style(body, width))).height }
#let split-notes(body, width, room) = {
  let fits(part) = tall-of(part, width) <= room
  let paras = paragraphs(body)
  let whole = paras.len()
  while whole > 0 and not fits(joined(paras.slice(0, whole))) { whole -= 1 }
  if whole == paras.len() { return (joined(paras), none) }
  let head = paras.slice(0, whole)
  let pieces = words(paras.at(whole))
  let (low, high) = (0, pieces.len())
  while low < high {
    let mid = calc.ceil((low + high) / 2)
    if fits(joined(head + (pieces.slice(0, mid),))) { low = mid } else { high = mid - 1 }
  }
  // A page or column that already holds a paragraph does not end on one line of the next.
  if head.len() > 0 and low < pieces.len() and tall-of(joined((pieces.slice(0, low),)), width) < 1.5 * pitch { low = 0 }
  let first = if low == 0 { head } else { head + (pieces.slice(0, low),) }
  let rest = (if low < pieces.len() { (pieces.slice(low),) } else { () }) + paras.slice(whole + 1)
  (
    if first.len() > 0 { joined(first) } else { none },
    if rest.len() > 0 { joined(rest) } else { none },
  )
}
// Two balanced columns: the least column height that holds the second column's share.
// Hands back the columns and the height of the taller one.
#let balanced(body, width, gutter) = {
  let column = (width - gutter) / 2
  let tall = tall-of(body, column)
  let holds(h) = {
    let (first, second) = split-notes(body, column, h)
    first != none and tall-of(second, column) <= h
  }
  let (low, high) = (tall / 2, tall)
  for _ in range(9) {
    let mid = (low + high) / 2
    if holds(mid) { high = mid } else { low = mid }
  }
  let (first, second) = split-notes(body, column, high)
  let height = calc.max(tall-of(first, column), tall-of(second, column))
  (
    grid(columns: (column, column), column-gutter: gutter, notes-style(first, column), if second != none { notes-style(second, column) }),
    height,
  )
}

// Write-in lines in two columns, each a space to write in over its rule. With bottom, the last
// rule meets the foot of the height given and the spare room goes above the first line.
#let write-lines(width, height, bottom: false) = {
  let lines = calc.max(0, calc.floor((height - if bottom { 1mm } else { 0pt }) / write-h))
  if bottom and lines > 0 { v(height - lines * write-h) }
  if lines > 0 {
    block(width: width, above: 0pt, below: 0pt, grid(columns: (1fr, 1fr), column-gutter: notes-gutter, ..range(2).map(_ => stack(..range(lines).map(_ => block(width: 100%, height: write-h, stroke: (bottom: hair + rule)))))))
  }
}

#heading(level: 2)[Notes]
#let overflow = state("overflow", none)
#context {
  let room = page.height - margin - foot - here().position().y - 1mm
  let full = page.width - 2 * margin
  let width = if portrait != none { full - portrait-size.width - notes-gutter } else { full }
  let column = (width - notes-gutter) / 2
  // Beside a portrait the notes take the frame's height, so the last rule meets its foot.
  let region = if portrait != none { calc.max(room, portrait-size.height) } else { room }
  let notes = if notes-body == "" {
    write-lines(width, region, bottom: portrait != none)
  } else {
    // Two full columns hold the notes, or each column stops short of the "continued" line and
    // fills to it, so both columns end level and the rest runs on to page 3.
    let fill-two(body, height) = {
      let (first, after) = split-notes(body, column, height)
      let (second, rest) = if after == none { (none, none) } else { split-notes(after, column, height) }
      (first, second, rest)
    }
    let (_, _, rest) = fill-two(notes-body, room)
    let (first, second, rest) = if rest == none { (none, none, none) } else { fill-two(notes-body, room - continued-h) }
    overflow.update(rest)
    if rest == none {
      let (typed, tall) = balanced(notes-body, width, notes-gutter)
      block(width: width, height: region, above: 0pt, below: 0pt, {
        qm.region("$body", typed)
        write-lines(width, region - tall - if portrait != none { 0pt } else { 1mm }, bottom: portrait != none)
      })
    } else {
      block(width: width, height: room, {
        qm.region("$body", grid(
          columns: (column, column),
          column-gutter: notes-gutter,
          if first != none { notes-style(first, column) },
          if second != none { notes-style(second, column) },
        ))
        place(bottom + right, turn-line(<more-notes>))
      })
    }
  }
  if portrait != none {
    // Where the region is taller than the frame, the write-in lines run on under it.
    let under = calc.max(0, calc.floor((region - portrait-size.height - 2mm) / write-h))
    grid(columns: (1fr, portrait-size.width), column-gutter: notes-gutter, notes, {
      qm.region("portrait", block(above: 0pt, below: 0pt, stroke: hair + rule, portrait))
      if under > 0 and overflow.get() == none {
        v(region - portrait-size.height - under * write-h)
        stack(..range(under).map(_ => block(width: 100%, height: write-h, stroke: (bottom: hair + rule))))
      }
    })
  } else {
    notes
  }
}

// Page 3 and after: what the first two pages have no room for, in their order.
#context {
  let cards = query(<features-rest>)
  if spells-turn or overflow.final() != none or (cards.len() > 0 and cards.first().value.len() > 0) { pagebreak() }
}

#if spells-turn {
  spell-heading([#heading(level: 2)[Spells, continued] <more-spells>])
  let rest = spells.slice(spells-front)
  let half = calc.ceil(rest.len() / 2)
  grid(
    columns: (1fr, 1fr),
    column-gutter: notes-gutter,
    spell-rows(rest.slice(0, half), 0, 38mm),
    spell-rows(rest.slice(half), 2 * half - rest.len(), 38mm),
  )
  v(6mm)
}

#context {
  let rest = overflow.final()
  if rest != none [
    #heading(level: 2)[Notes, continued] <more-notes>
    #context {
      let full = page.width - 2 * margin
      let column = (full - notes-gutter) / 2
      let room = page.height - margin - foot - here().position().y - 1mm
      qm.region("$body", if tall-of(rest, column) <= 2 * room - 3 * pitch { balanced(rest, full, notes-gutter).first() } else { columns(2, gutter: notes-gutter, notes-style(rest, column)) })
    }
    #v(6mm)
  ]
}

#context {
  let cards = query(<features-rest>)
  let cards = if cards.len() > 0 { cards.first().value } else { () }
  if cards.len() > 0 [
    #heading(level: 2)[Features and traits, continued] <more-features>
    #let width = (page.width - 2 * margin - 12mm) / 3
    #let heights = cards.map(c => measure(feature-card(c, width)).height)
    #let packs(limit) = {
      let (column, used) = (1, 0pt)
      for h in heights {
        let need = if used == 0pt { h } else { used + card-gap + h }
        if need <= limit { used = need } else { column += 1; used = h }
      }
      column <= 3
    }
    #let limit = calc.max(..heights)
    #while not packs(limit) { limit += 2mm }
    #let stacked = columns(3, gutter: 6mm, stack(spacing: card-gap, ..cards.map(c => feature-card(c, 100%))))
    #if limit + head-h < page.height - 2 * margin - foot { block(height: limit + 1mm, breakable: false, stacked) } else { stacked }
  ]
}
