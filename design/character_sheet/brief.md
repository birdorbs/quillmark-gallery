# Character sheet

## The document's job

A character sheet holds one player's character for a tabletop role-playing game, read at the table all evening. The stable facts (identity, scores, skills, abilities, kit) are typed; what changes every scene (current health, spent uses, coins) is pencilled.

## Convention

There is no standard. Whatever the game, a sheet carries the character's and player's names, identity lines, a handful of scores, skills, tracks of boxes for health or stress, numbers looked up at the table (armour, speed), attacks or spells with a rules note, inventory, money and background. Players print it at home.

**Generic, not a system.** The writer names every score, skill and track, so one quill serves a d20 game, a dice-pool game or a homebrew. Game mechanics are not protected by copyright (US Copyright Office, Games), nor is a blank form (Circular 33); a publisher's wording, art and sheet design are. The quill carries none of them, so `origin: original`.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `name` | text, max 48 | "The character's name, not the player's." The title. |
| `player` | text, max 40 | Who plays them. |
| `game` | text, max 40 | The game or campaign. |
| `identity` | rows of `label` (max 16), `value` (max 20); max 6 | Ancestry, Calling, Level: labels differ by game. |
| `stats` | rows of `name` (max 16), `abbreviation` (max 6), `score` (text, max 4); max 8 | `score` is text: games write 14, d8, +2 or Good. |
| `modifiers` | enum `as_typed`, `d20`; default `as_typed` | `d20` computes a modifier for each score that is an unsigned whole number from 1 to 30; anything else prints as typed, so a "+2" is never read as a score. It also shapes the blank boxes (Stats). |
| `skills` | rows of `name` (max 22), `stat` (max 6), `rating` (text, max 4), `trained` (boolean); max 24 | `stat`: "the abbreviation of the stat this skill uses, as written in Stats." `trained` fills the mark before the name. |
| `tracks` | rows of `name` (max 20), `boxes` (integer?, 1 to 999), `note` (max 16); max 6 | Hit points, stress, luck. Up to 20 boxes draw as tick boxes in rows of ten; above 20 a write-in box reads "___ of 64", and with `boxes` blank "___ of ___". `note` prints at the right of the name line. |
| `at_a_glance` | rows of `label` (max 14), `value` (max 8); max 8 | Armour, speed, initiative. |
| `inventory` | rows of `item` (max 32), `quantity` (number?, min 0), `note` (max 24); max 20 | `quantity` is optional so a blank prints no "0". |
| `purse` | array of text (max 10); max 4 | The coins the game uses (Gold, Silver; Credits). Amounts are pencil. |
| `portrait` | image | The description asks for a one-line `alt`. Empty, its frame prints for a sketch. |
| `appearance` | richtext, lines, max 280 | Beside the portrait. |
| `paper` | enum `us_letter`, `a4` | Declared last. |
| body | richtext | Background and notes, on the back. |

Card kind `ability` (title "Abilities"): an attack, spell, move or talent. `name` (max 32), `tag` (max 28: "Spell, 1st circle"), `roll` (max 40: "+5, 1d8+3 piercing"), `uses` (integer?, 1 to 10: that many tick boxes), `recharge` (max 16: "per rest"). Body: the rule, up to five lines (about 190 characters on letter, 180 on A4); longer warns. A card because it holds prose; one with no name and no body is absent.

Left out: current values and coin amounts (pencil); a note under each stat (no room); experience (an identity row or a track); fixed skill lists, proficiency and saving throws (system-specific; a d20 game types them as glance boxes and skills).

## What the plate computes

With `modifiers: d20`, floor((score − 10) / 2) with a true minus or plus sign (15 gives +2, 8 gives −1). The tick boxes, blank sets and write-in lines. The "continued" lines and page numbers ("1 of 2").

## Design

The idea is a **field ledger**: square boxes on hairline rules, capital labels above each, and one recurring device, the **tick box** (4.5 mm, 1.5 mm gaps), which draws tracks, ability uses and, at 3 mm, the trained mark before each skill: one family of marks, empty or filled.

- **Typefaces.** Alegreya Sans throughout, in Regular and Italic (text), Medium (labels, the roll line), Bold and Bold Italic (ability names, large figures, strong emphasis) and ExtraBold (the character's name). Lining tabular figures in boxes, old-style in notes.
- **Type scale.** Four sizes: name 22 pt; large figures 18 pt; set text 9.5/12.5 pt; labels 7.5 pt full capitals, Medium, tracked +8% (5 pt cap height, for arm's length in dim light).
- **Palette.** Black text; rules and empty boxes 55% grey, dark enough to photocopy, light enough for pencil to read over; one accent, oxblood (#7A2E2A, white on it 9.3:1), on the stat tabs and filled trained marks. It prints dark grey in black and white. Write-in lines are 7.5 mm apart, typed rows 6 mm.

**Header.** The name sits alone in a 126 mm cell (121 mm on A4), fitted down from 22 pt (about 37 characters at 22 pt, 48 at 17 pt; below 16 pt it warns). Player and game stack in a 60 mm cell at the right, one line each.

**Stats.** The row is shared equally (190 mm / n; 23 mm each at eight), boxes at least 15 mm. A stat's `name` prints above its box when it fits, else its `abbreviation`; if neither fits, it warns. With `as_typed`, the score is the large figure. With `d20`, the modifier is the large figure, since a player rolls with it, and the score sits in an oxblood tab at the box's foot, white Bold 9.5 pt. An empty score prints an empty tab (a 55% grey outline) under the empty box, so a d20 blank has room for both numbers; a typed score the rule does not read prints large with no tab.

**Ability cards.** 58 mm wide on letter, 55.5 mm on A4: name, tag, roll, then uses as tick boxes in rows of five (28.5 mm) with `recharge` beside them, then the rule. With 2 mm insets a card is 31 mm tall with two lines of rule, 44 mm with five, 50 mm with five and two rows of uses.

**Space budget** (0.5 in margins; content 190 × 254 mm on letter, 185 × 272 mm on A4). Front: header 16 mm, identity 11, stats 26, gaps 12, leaving 189 mm (A4 207) for a left column of 122 mm (A4 117) and a right column of 62 mm.

| Region | Height | Holds |
| --- | --- | --- |
| Skills, left: two columns of 12 rows at 6 mm | 78 mm | 24; a row is mark 4.5, name 29, stat 10, rating 7 = 55.5 mm |
| Abilities, left: two columns | 105 mm (A4 123) | 6 typical cards (3 × 31 + gaps = 99 mm a column) or 4 of the largest (2 × 50 + 4 = 104 mm) |
| At a glance, right: 2 × 4 boxes, 29 × 12 mm | 62 mm | 8 |
| Tracks, right: a name line and two rows of ten, 19.5 mm each | 117 mm | 6; 185 of 189 mm with the glance boxes |
| Back, right: portrait, purse (2 × 2 boxes, 29 × 10 mm, label above), appearance | 70 + 24 + 32 mm, 144 with gaps | |
| Back, left: inventory, label, 20 rows at 6 mm, 2 write-in lines | 141 mm | 20 |
| Back, foot: notes, two columns of 92 mm (A4 89.5), 6 mm gutter | 104 mm (A4 122) | about 70 characters a line, 44 lines, 3,000 characters |

What gives way: the notes are the last element in page 2's flow, so beyond their box they break onto page 3 by themselves as "Notes, continued". Abilities that miss the front follow there, "Abilities, continued" in three columns; no card splits (`breakable: false`). Page 3 is its own sheet, so pages 1 and 2 stay duplex; an area that overflows ends "Continued on page 3" in label style. Everything else is capped to its region.

**Accessibility.** The character's name is the level 1 heading and the PDF title; section labels are level 2. Tags follow header, identity, stats, skills, at a glance, tracks, abilities, then the back.

## The blank, and little and a lot

A **paper form**, printed blank for pencil. One rule serves the blank and a sparse sheet: **an empty list prints its blank set; a list with rows prints only its rows.** The blank sets are six stat boxes with write-in label lines, four identity cells, three tracks of ten and four purse boxes. Typed stats and identity share their row. Whatever is typed, skills pad to 24 with write-in lines, at a glance to eight empty boxes, abilities fill their area with ruled empty cards, and inventory and both notes columns pad to their foot. The portrait frame always prints.

A row with a name and no value prints its empty box, so a group can name their game's stats, skills and tracks once and print blanks for the table.

## Paper

`paper`: `us_letter` (default) and `a4`. Two pages, duplex; A4's extra height goes to abilities and notes.

## Fonts and scripts

Alegreya Sans (SIL OFL 1.1) has static instances from Thin to Black with italics, and the true minus, ×, en dash, curly quotes, Þ and Ł, and `lnum`, `onum`, `tnum` and `pnum`. A name in another script draws `typst::missing_glyph`.

## Example

Odile Marsh, a lamplighter in "Lanterns of Vell", an invented homebrew of canal-city mysteries: four stats (Brawn 2, Finesse 3, Wits 4, Heart 3), eight skills, tracks for Grit (6) and Luck (3), four abilities ("Last Ember", 1 use per night), a canal-boat kit list and a paragraph of background. A `d20.md` fixture shows computed modifiers on six stats and a track of 64.

## To settle at build

- The `d20` parse (digits only, 1 to 30), stated in the `modifiers` and `score` descriptions.
- The widths behind the caps (about 0.39 em in set text, 0.68 em in tracked capitals): measure, and adjust a cap where a region overruns.
- Word: drawn boxes likely raise `docx::rasterized`, padding lines `docx::spacing_dropped`.
- Regions: computed modifiers claim their `score` row. `portrait` takes no example, so a fixture carries the attachment.
- The budget, at the maximal fixture on both papers.

## Open question for the gallery's owner

Ship an SRD quill too? A `character_sheet_srd` on SRD 5.2.1 (CC BY 4.0) would fix six abilities and eighteen skills, compute proficiency from level and carry the SRD's attribution, with `origin: built-from-standard`. It is the most asked-for sheet and the riskiest for trade dress.

## Sources

- https://en.wikipedia.org/wiki/Character_sheet
- https://www.copyright.gov/register/tx-games.html
- https://www.copyright.gov/circs/circ33.pdf
- https://dnd.wizards.com/resources/systems-reference-document
- https://github.com/google/fonts/tree/main/ofl/alegreyasans
- https://ctan.org/tex-archive/fonts/alegreya
- https://en.wikipedia.org/wiki/Ruled_paper
