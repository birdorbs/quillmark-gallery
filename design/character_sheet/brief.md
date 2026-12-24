# 5e character sheet

## The document's job

One player's fifth-edition character, read at the table all evening. Stable facts (scores, proficiencies, class, kit, features) are typed; what changes every scene (current hit points, spent dice and slots, death saves, coins) is pencilled. The plate does the arithmetic, which shows what a quill can compute.

## Convention and licence

Rules terms come from the System Reference Document 5.2.1, the newest on the publisher's SRD page. Its Legal Information (p. 1) says it is provided "under the terms of the Creative Commons Attribution 4.0 International License (“CC-BY-4.0”)", provided that this statement is included in any work:

> This work includes material from the System Reference Document 5.2.1 (“SRD 5.2.1”) by Wizards of the Coast LLC, available at https://www.dndbeyond.com/srd. The SRD 5.2.1 is licensed under the Creative Commons Attribution 4.0 International License, available at https://creativecommons.org/licenses/by/4.0/legalcode.

It adds: "Please do not include any other attribution to Wizards or its parent or affiliates other than that provided above. You may, however, include a statement on your work indicating that it is “compatible with fifth edition” or “5E compatible.”" The sheet prints the statement word for word at the foot of page 2, blank too, names no publisher or brand elsewhere, and calls itself a "5e character sheet". `provenance.yaml`: `origin: built-from-standard`, `blank: paper-form`, source SRD 5.2.1 at the URL above, `version: "5.2.1"`, `licence.wording: CC-BY-4.0`, `attribution:` the statement, `recheck: quarterly`. The layout is our own (a band of six abilities across the top, an alphabetical skill ledger), not the official sheet's arrangement or trade dress.

**Rules terms, as read in the SRD 5.2.1 PDF:** the six abilities, Strength, Dexterity, Constitution, Intelligence, Wisdom, Charisma (p. 5); scores 1 to 30 and their modifiers (Ability Modifiers table, pp. 5–6); saving throw proficiency (pp. 6, 9); Proficiency Bonus +2 at levels 1–4, +3 at 5–8, +4 at 9–12, +5 at 13–16, +6 at 17–20 (p. 8, and Character Advancement, p. 24); Expertise "doubles the Proficiency Bonus" (p. 8); Heroic Inspiration, never more than one (p. 8); the eighteen skills (Skills table, p. 9): Athletics (Str); Acrobatics, Sleight of Hand, Stealth (Dex); Arcana, History, Investigation, Nature, Religion (Int); Animal Handling, Insight, Medicine, Perception, Survival (Wis); Deception, Intimidation, Performance, Persuasion (Cha); death saves, three successes to become Stable, three failures to die (pp. 17–18); passive Perception, initiative, Armor Class, Hit Points and Hit Point Dice (Fill In Numbers, p. 23); one more Hit Die each level (Gaining a Level, p. 24); spell save DC and spell attack bonus (p. 24). Slot counts (at most 4 at any level, in the Wizard and Warlock Features tables), spell levels 0 to 9 and the five coins (CP, SP, EP, GP, PP) come from the OmnisGM transcription of SRD 5.2.1, since the PDF's fetched text stopped at p. 26.

## Fields

Ungrouped fields in the writer's order, `paper` last among them, then the one group.

| Field | Type | Why |
| --- | --- | --- |
| `name` | text, max 40 | "The character's name, not the player's." |
| `player` | text, max 40 | |
| `class` | text, max 24 | "Wizard", or "Fighter 3, Rogue 2". |
| `level` | integer?, 1 to 20 | Drives Proficiency Bonus and Hit Dice. |
| `subclass`, `species`, `background` | text, max 24, 20, 20 | |
| `alignment` | text, max 16 | |
| `portrait` | image, optional | A picture of the character. Blank: nothing prints and page 2 keeps its full notes area. |
| `strength` … `charisma` | integer?, 1 to 30, each | Ungrouped, `ui.compact`, high in the form. Blank: pencil it in. |
| `saving_throws` | matrix of the six abilities | Tick the proficient saves. |
| `skills` | matrix of the eighteen skills; column `expertise` (boolean, default false) | Tick proficiency. Each skill's ability is the plate's, from the SRD table. |
| `armor_class`, `speed`, `hit_point_maximum` | integer?, min 0 (HP maximum min 1) | The writer's facts: armour and species vary. Speed in feet. |
| `hit_point_dice` | text, max 12 | "5d6", or "3d10, 2d8". |
| `spellcasting_ability` | enum of the six abilities | Blank: no DC or attack. |
| `attacks` | rows of `name` (max 20), `attack_bonus` (text, max 4), `damage` (max 24), `notes` (max 16); max 5 | Typed: weapon properties change the ability. |
| `spells` | rows of `name` (max 28), `level` (integer?, 0 to 9), `prepared` (boolean), `notes` (max 24); max 18 | Sorted by level; 0 prints "C". |
| `equipment` | rows of `item` (max 28), `quantity` (number?, min 0); max 12 | |
| `training_and_languages` | richtext, lines, max 240 | Armour, weapons, tools, languages. |
| `pencil_totals` | boolean, default false | Prints computed boxes empty, for players whose features change the numbers. |
| `paper` | enum `us_letter`, `a4` | |
| `spell_slots` | object of `level_1` … `level_9`, integer?, 1 to 4 | The one group, late in the task. |
| body | richtext | Backstory, appearance and notes. |

Card kind `feature`: a class feature, species trait or feat. `name` (max 28), `uses` (integer?, 1 to 10: that many tick boxes, in rows of five), `recharge` (max 16: "Long Rest"). Body: the rule, up to five lines (about 190 characters on letter, 180 on A4); longer warns. A card with no name and no body is absent.

Pencil only, never stored: current and temporary hit points, spent dice and slots, death saves, Heroic Inspiration, experience points, coin amounts.

## What the plate computes

A value computes only when all its inputs are typed; otherwise, or with `pencil_totals`, its box prints empty.

- Ability modifier: floor((score − 10) / 2), matching the SRD table (1 gives −5, 30 gives +10), with true minus and plus signs.
- Proficiency Bonus: 2 + floor((level − 1) / 4), matching the table at every level.
- Save: modifier, plus Proficiency Bonus if ticked. Skill: its ability's modifier, plus the bonus if ticked, twice it with `expertise`.
- Passive Perception: 10 + the Perception total (p. 23).
- Initiative: the Dexterity modifier (p. 23).
- Spell save DC: 8 + spellcasting modifier + Proficiency Bonus. Spell attack bonus: spellcasting modifier + Proficiency Bonus (p. 24).
- Hit Dice to tick: `level` boxes; with no level, a write-in "___".
- Spell order, "continued" lines, page numbers.

## Design

The idea is a **field ledger**: square boxes on hairline rules, capital labels above, and one recurring device, the **tick box** (4.5 mm, 1.5 mm gaps). It draws Hit Dice, death saves, Heroic Inspiration, uses and slots, and at 3 mm the proficiency, expertise, save and prepared marks.

- **Typefaces.** Alegreya Sans throughout: Regular and Italic (text), Medium (labels), Bold and Bold Italic (names, large figures), ExtraBold (the character's name). No provenance.yaml under `kits/` or `quills/` names Alegreya (grep, 2026-12-24), so "Its own voice" holds: the gallery's one humanist sans, its calligraphic lilt suiting the game table. Lining tabular figures in boxes.
- **Type scale.** Name 22 pt; large figures 18 pt; text 9.5/12.5 pt; labels 7.5 pt capitals, Medium, tracked +8%. The attribution sets at 7.5 pt Regular, sentence case.
- **Palette.** Black text; rules and empty boxes 55% grey; one accent, oxblood #7A2E2A (white on it 9.3:1), on the score tabs and filled marks. Dark grey in black and white. Typed rows 6 mm, write-in lines 7.5 mm.

**Abilities band.** Six boxes, 31.7 mm each (A4 30.8): name above ("CONSTITUTION" about 22 mm), modifier as the large figure, score in white Bold in an oxblood tab (blank: an empty grey tab), then the save row.

**Space budget** (0.5 in margins: 190 × 254 mm on letter, 185 × 272 mm on A4).

Page 1: header 16 (the name in a 126 mm cell, fitted from 22 pt down to 16 pt, then it warns; player and an XP write-in in a 60 mm cell), identity band 11 (class 44, level 12, subclass 34, species 32, background 32, alignment 26, five 2 mm gaps = 190; A4 takes 5 mm from class and subclass), abilities 30 and gaps 12. That is 69 mm, leaving 185 (A4 203).

| Column | Region | Height |
| --- | --- | --- |
| Left, 122 (A4 117) | Skills: label, two columns of 9 rows at 6 mm. A row is marks 3 + 3 and gaps 3, name 29, ability 8, total 8 = 54, so 114 with the gutter | 59 |
| | Attacks: label, header, 5 rows | 40 |
| | Features: two columns of cards 58 mm wide (A4 55.5). A card is 9 mm, plus 6 per row of uses, plus 4.4 per line: 22 to 37 mm. Holds 4 to 6 | 78 (A4 96) |
| Right, 62 | AC, Initiative, Speed, Proficiency Bonus, Passive Perception, HP maximum: 2 × 3 boxes, 29 × 12 | 45 |
| | Current and temporary HP, pencil boxes 29 × 18 | 23 |
| | Hit Point Dice: the dice, then two rows of ten boxes (58.5 mm wide) | 19.5 |
| | Death saves, 2 × 3 boxes; Heroic Inspiration, one box | 25 |
| | Training and languages, 8 lines (A4 11) | 53 |

Left: 59 + 40 + 78 + 8 of gaps = 185. Right: 165.5 + 16 of gaps = 181.5. A4's extra 18 mm goes to features and training.

Page 2: spellcasting band 37 (three 29 × 12 boxes for ability, DC and attack; nine slot cells 21.1 mm wide, A4 20.5, each a 2 × 2 box group and a write-in total), gap 4, middle 118 (A4 136), gap 4, notes 83, attribution 8. That is 254 (A4 272).

| Region | Holds |
| --- | --- |
| Middle left: spells, label, header, rows of mark 3, level 6, name 58, notes 46 = 114.5 mm | 18 rows (A4 21) |
| Middle right: coins, five 29 × 10 boxes in three rows (39 mm), then equipment rows (77 mm) | 12 rows (A4 15) |
| Notes: two columns of 92 mm (A4 89.5), 6 mm gutter | about 70 characters a line, 34 lines, 2,400 characters |

**Portrait.** When `portrait` is filled, it stands at the right end of the notes region on page 2, beside the backstory and appearance it belongs with: a 56 × 75 mm frame (3:4) on both papers, with the ledger's hairline. The picture fills the frame, cropped from the centre and never stretched. Notes then set in two columns beside it, 61 mm each on letter and 58.5 mm on A4, 6 mm gutters, about 1,500 characters before they run on to page 3. Spells, coins and equipment do not move. With no portrait, nothing marks its absence, and the blank form prints none.

What gives way: notes are the last element in page 2's flow, so they break onto page 3 as "Notes, continued"; features that miss the front follow in three columns, each card whole (`breakable: false`). Each overflowing area ends "Continued on page 3". Page 3 is its own sheet, so pages 1 and 2 stay duplex. All else is capped.

**Accessibility.** The name is the level 1 heading and PDF title; region labels are level 2; tags follow the budget's order.

## The blank

A **paper form** for pencil. Computed boxes print empty; abilities, saves and skills always print in full. Every list pads to its foot with write-in lines; features fill their area with ruled empty cards. Unanswered slot counts print four boxes and a write-in total; once any count is typed, untyped levels print a dash.

## Paper

`us_letter` (default) and `a4`. Two pages, duplex.

## Fonts and scripts

Alegreya Sans (SIL OFL 1.1), static instances; earlier reviews confirmed the minus, ×, en dash, curly quotes, Þ, Ł, `lnum` and `tnum`. Other scripts draw `typst::missing_glyph`.

## Example

Odile Marsh, a human Wizard 5, background "Canal archivist": Str 8, Dex 14, Con 13, Int 17, Wis 12, Cha 10; saves Int and Wis; skills Arcana, History, Insight, Investigation. The plate prints Proficiency Bonus +3, Int save +6, Wis save +4, Arcana +6, passive Perception 11, initiative +2, spell save DC 14, spell attack +6, five Hit Dice boxes. Typed: AC 12, speed 30, HP maximum 27, "5d6", slots 4, 3, 2, nine spells, four features, a canal-boat kit, a paragraph of backstory.

## To settle at build

- The matrices in the form: whether 18 members read well with `ui.compact`, and whether a ticked-only column suits `expertise`. Fallback: booleans in a group.
- Regions: each computed box claims its inputs' paths (a skill total its matrix row).
- Measure widths behind the caps; expect `docx::rasterized` for boxes.
- Check the attribution against the PDF character for character, and the transcribed terms.
- The budget at the maximal fixture, both papers.
- The portrait at both papers, with a tall, a wide and a very small picture; the crop must keep a centred face.
- The example ships no portrait, so its page 2 shows the full notes area. A `portrait` fixture shows the other layout, with a picture drawn for it (original, licence recorded).

## Sources

- https://www.dndbeyond.com/srd
- https://media.dndbeyond.com/compendium-images/srd/5.2/SRD_CC_v5.2.1.pdf
- https://rules.omnisgm.com/en/dnd/srd-5.2/classes/wizard/
- https://rules.omnisgm.com/en/dnd/srd-5.2/classes/warlock/
- https://rules.omnisgm.com/en/dnd/srd-5.2/equipment/
- https://rules.omnisgm.com/en/dnd/srd-5.2/spells/
- https://creativecommons.org/licenses/by/4.0/legalcode
- https://github.com/google/fonts/tree/main/ofl/alegreyasans
