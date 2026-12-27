# 5e character sheet

## The document's job

One player's fifth-edition character, read at the table all evening. Stable facts (scores, proficiencies, class, kit, features) are typed; what changes every scene (current hit points, spent dice and slots, death saves, coins) is pencilled. The plate does the arithmetic, which shows what a quill can compute.

## Convention and licence

Rules terms come from the System Reference Document 5.2.1, the newest on the publisher's SRD page. The rules were read in the publisher's PDF (https://media.dndbeyond.com/compendium-images/srd/5.2/SRD_CC_v5.2.1.pdf, the whole file, 6,031,375 bytes); page numbers below are its own. Its Legal Information (p. 1) says it is provided "under the terms of the Creative Commons Attribution 4.0 International License (“CC-BY-4.0”)", provided that this statement is included in any work:

> This work includes material from the System Reference Document 5.2.1 (“SRD 5.2.1”) by Wizards of the Coast LLC, available at https://www.dndbeyond.com/srd. The SRD 5.2.1 is licensed under the Creative Commons Attribution 4.0 International License, available at https://creativecommons.org/licenses/by/4.0/legalcode.

It adds: "Please do not include any other attribution to Wizards or its parent or affiliates other than that provided above. You may, however, include a statement on your work indicating that it is “compatible with fifth edition” or “5E compatible.”" The sheet prints the statement word for word at the foot of page 2, blank too, names no publisher or brand elsewhere, and calls itself a "5e character sheet". `provenance.yaml`: `origin: built-from-standard`, `blank: paper-form`, source SRD 5.2.1 at the URL above, `version: "5.2.1"`, `licence.wording: CC-BY-4.0`, `attribution:` the statement, `recheck: quarterly`; its `changes` say that the example and fixtures name SRD classes, features, spells and weapons and paraphrase their rules, which stay SRD material under CC-BY-4.0, with only the rest of the example MIT-0. The layout is our own (a band of six abilities across the top, an alphabetical skill ledger), not the official sheet's arrangement or trade dress.

**Rules terms, as read in the SRD 5.2.1 PDF:** the six abilities, Strength, Dexterity, Constitution, Intelligence, Wisdom, Charisma (p. 5); scores 1 to 30 and their modifiers (Ability Modifiers table, pp. 5–6); saving throw proficiency (pp. 6, 9); Proficiency Bonus +2 at levels 1–4, +3 at 5–8, +4 at 9–12, +5 at 13–16, +6 at 17–20 (p. 8, and Character Advancement, p. 24); Expertise "doubles the Proficiency Bonus" (p. 8); Heroic Inspiration, never more than one (p. 8); the eighteen skills (Skills table, p. 9): Athletics (Str); Acrobatics, Sleight of Hand, Stealth (Dex); Arcana, History, Investigation, Nature, Religion (Int); Animal Handling, Insight, Medicine, Perception, Survival (Wis); Deception, Intimidation, Performance, Persuasion (Cha); death saves, three successes to become Stable, three failures to die (pp. 17–18); passive Perception, initiative, Armor Class, Hit Points and Hit Point Dice (Fill In Numbers, p. 23); one more Hit Die each level (Gaining a Level, p. 24); spell save DC and spell attack bonus (p. 24). The same PDF gives the nine alignments (pp. 22–23), the standard and rare languages, "Passive Perception = 10 + Wisdom (Perception) check modifier", "Spell save DC = 8 + spellcasting ability modifier + Proficiency Bonus" and "Spell attack bonus = spellcasting ability modifier + Proficiency Bonus" (p. 24), and the abbreviation GP (Starting Equipment at Higher Levels).

**Rules facts in the example and fixtures**, from the same PDF, never from memory:

- **Spell slots** (Wizard Features, p. 77): 4, 3 and 2 at level 5 with 4 cantrips and 9 prepared spells; 4, 3, 3, 3 and 2 at level 10 with 5 cantrips and 15. No class has more than 4 slots at a level, hence the slot fields' maximum.
- **Coins** (p. 89): Copper (CP), Silver (SP), Electrum (EP), Gold (GP) and Platinum (PP) Pieces.
- **The Wizard** (pp. 77–78): saves, skill list, weapon and armor training, Ritual Adept, Arcane Recovery and Scholar. The spellbook starts with six level 1 spells and gains two each Wizard level after 1. The Evoker (p. 82) adds two Evocation spells free at level 3 (Evocation Savant) and one more on reaching each new level of slots, so the book holds 17 at level 5 and 29 at level 10.
- **Pools**: Sorcery Points and Focus Points reach 20 at level 20, hence the `uses` maximum.
- **Species**: Dwarven Toughness and the Dwarf's Speed (p. 84); the Human's Skillful, one more skill (p. 86).
- **Weapons**: the Quarterstaff's and the Dagger's damage and properties. **Spells**: the level of each, and every note beside it, from its own entry (pp. 107–175).

The maximal fixture's features and spells are invented, not rules.

## Fields

Ungrouped fields in the writer's order, `paper` last among them, then the one group.

| Field | Type | Why |
| --- | --- | --- |
| `name` | text, max 40 | "The character's name, not the player's." |
| `player` | text, max 40 | |
| `class` | text, max 30 | "Wizard", or "Fighter 3, Rogue 2". Thirty characters, so three classes with their levels fit ("Fighter 3, Rogue 2, Wizard 1"); thirty ordinary characters print at full size in the class cell on both papers, and the cell is fitted to its real width, which A4 narrows. |
| `level` | integer?, 1 to 20 | Drives Proficiency Bonus and Hit Dice. |
| `subclass`, `species`, `background` | text, max 24, 20, 20 | |
| `alignment` | text, max 16 | |
| `portrait` | image | A picture of the character. Blank: nothing prints and page 2 keeps its full notes area. |
| `strength` … `charisma` | integer?, 1 to 30, each | Ungrouped, `ui.compact`, high in the form. Blank: pencil it in. |
| `saving_throws` | matrix of the six abilities, `ui.compact` | Tick the proficient saves. |
| `skills` | matrix of the eighteen skills, `ui.compact`; column `expertise` (boolean, default false) | Tick proficiency; Expertise sits in a ticked skill's details, so it cannot be set on a skill the character is not proficient in. Each skill's ability is the plate's, from the SRD table. |
| `armor_class`, `speed`, `hit_point_maximum` | integer?, min 0 (HP maximum min 1) | The writer's facts: armour and species vary. Speed in feet. |
| `hit_point_dice` | text, max 16 | "5d6", or "3d10, 2d8". Sixteen characters hold any three classes' dice, such as "10d10, 6d8, 4d6". |
| `spellcasting_ability` | enum of the six abilities | Blank: no DC or attack. |
| `attacks` (title Weapons and attacks) | rows of `name` (max 20), `attack_bonus` (text, max 5, title Attack), `damage` (max 24), `notes` (max 16); max 5 | Typed: weapon properties change the ability. Five characters so a save can be written as "DC 14". |
| `spells` | rows of `name` (max 28), `level` (integer?, 0 to 9), `prepared` (boolean), `notes` (max 24); max 80 | Sorted by level; 0 prints "C", with no prepared box, since a cantrip is always ready. A blank level sorts last, and its help says so. Page 2 has 18 rows on letter and 21 on A4, and a longer list runs on to page 3: a level 10 Evoker knows 5 cantrips and 29 spells, a level 20 one 58 with none copied from a scroll. |
| `equipment` | rows of `item` (max 28), `quantity` (number?, 0 to 9999); max 15 | Letter's 15 rows; A4 adds three to write in. The 10 mm Qty column holds four figures, so the schema bounds the quantity there. |
| `training_and_languages` | richtext, lines, max 240 | Armour, weapons, tools, languages. |
| `pencil_totals` | boolean, default false | Prints every computed box empty: ability modifiers, saves, skills, initiative, passive Perception, Proficiency Bonus, spell save DC and attack. Its help names the cases: a feature that adds to initiative, to every skill or ability check, or to every saving throw, or a magic item that adds to saves or spell attacks. |
| `paper` | enum `us_letter`, `a4` | |
| `spell_slots` | object of `level_1` … `level_9`, integer?, 0 to 4 | The one group, late in the task. 0 is allowed and reads as none, so a writer who types 0 for an empty level gets a dash, not an error. |
| body | richtext | Backstory, appearance and notes. |

**The matrices in the form.** The editor draws a matrix as a roster of checkboxes with a count ("4 selected"); with `ui.compact` the members sit side by side, and a ticked member of a matrix with columns opens a details disclosure holding them. Eighteen skills as a ticked roster read as the paper ledger does, and Expertise in a ticked skill's details matches the rule that Expertise needs proficiency. The fallback (36 booleans in a group) would let Expertise be ticked alone and doubles the rows, so the matrices stay. This was judged from the editor's code and `quillmark schema`; the form screenshot could not be taken in this workspace (Playwright's Chromium is unavailable), so the gallery's owner takes it in the final check.

Card kind `feature`: a class feature, species trait or feat. The card's title is its name (max 28), `uses` (integer?, 1 to 20: that many tick boxes, in rows of five, so that a pool such as Sorcery Points or Focus Points, which reach 20, can be ticked), `recharge` (max 16: "Long Rest"). Body: the rule, up to five lines (about 190 characters on letter, 180 on A4); longer warns at the card's body and prints in full, never cut. A card with no name and no body is absent. The quill's example document shows one card of each kind, so the example has one feature (Arcane Recovery) and the page pads with ruled empty cards; `fixtures/full.md` is the example with the brief's four features.

Pencil only, never stored: current and temporary hit points, spent dice and slots, death saves, Heroic Inspiration, experience points, coin amounts.

## What the plate computes

A value computes only when all its inputs are typed; otherwise, or with `pencil_totals`, its box prints empty. An unticked save or skill needs no level, since it adds no Proficiency Bonus: with the level blank it still prints its bare modifier, while ticked rows, Proficiency Bonus and the spell numbers print empty.

- Ability modifier: floor((score − 10) / 2), matching the SRD table (1 gives −5, 30 gives +10), with true minus and plus signs.
- Proficiency Bonus: 2 + floor((level − 1) / 4), matching the table at every level.
- Save: modifier, plus Proficiency Bonus if ticked. Skill: its ability's modifier, plus the bonus if ticked, twice it with `expertise`.
- Passive Perception: 10 + the Perception total (p. 23).
- Initiative: the Dexterity modifier (p. 23).
- Spell save DC: 8 + spellcasting modifier + Proficiency Bonus. Spell attack bonus: spellcasting modifier + Proficiency Bonus (p. 24).
- Hit Dice to tick: `level` boxes in rows of ten; with no level, two write-ins, Dice and Spent. The typed dice are summed ("3d10, 2d8" is 5; a bare "d6" counts 1) and the sheet warns at `hit_point_dice` when the sum is not the level.
- Spell order, "continued" lines, page numbers.

## Design

The idea is a **field ledger**: square boxes on hairline rules, capital labels above, and one recurring device, the **tick box** (4.5 mm, 1.5 mm gaps). It draws Hit Dice, death saves, Heroic Inspiration, uses and slots, and at 3 mm the proficiency, expertise, save and prepared marks.

- **Typefaces.** Alegreya Sans throughout: Regular and Italic (text), Medium (labels), Bold and Bold Italic (names, large figures), ExtraBold (the character's name, the ability modifiers and region titles). No other quill or kit sets it (the menu uses its serif sibling, Alegreya), and its calligraphic lilt suits the game table. Lining tabular figures in boxes.
- **Type scale.** Name 40 pt (fitted down to 18 pt, then it wraps to a second line; only a single unbreakable word is scaled below 18 pt to fit, and the warning says which happened); ability modifiers 30 pt, the figures a player reads out most; other large figures 20 pt, and 18 pt in the shallower spell boxes; region titles 8.5 pt ExtraBold capitals in oxblood, so a region is told from the labels inside it; text 9.5/12.5 pt; notes in table cells 8.5 pt; labels 7.5 pt capitals, Medium, tracked +8%. The attribution sets at 7.5 pt Regular, sentence case. Every face is a text cut, so nothing small has display hairlines. Figures are lining and tabular in boxes, every ledger cell (attack, damage and notes alike, so a row keeps one figure style) and the identity band (the level), lining in every capital label ("LEVEL 5"), old-style in running text.
- **Palette.** Black text; rules and empty boxes 55% grey; one accent, oxblood #7A2E2A (white on it 9.3:1), on region titles, score tabs and filled marks. Dark grey in black and white. Typed rows 6 mm, write-in lines 7.5 mm.

**Proficient skills** set their name and total in Bold beside the filled mark; the rest are Regular, so the eye finds what the character is good at.

**Abilities band.** Six boxes, 31.7 mm each (A4 30.8): name above ("CONSTITUTION" about 22 mm), modifier as the large figure, score in white Bold in an oxblood tab (blank: an empty grey tab), then the save row.

**Space budget** (0.5 in margins: 190 × 254 mm on letter, 185 × 272 mm on A4).

Page 1: header 20 (the name in a 126 mm cell; player over an experience-points write-in in a 60 mm cell, the player label level with the name's and the write-in's rule level with the name's), identity band 11 (class 44, level 12, subclass 34, species 32, background 32, alignment 26, five 2 mm gaps = 190; A4 takes 5 mm from class and subclass), abilities 30 and gaps 12. That is 69 mm, leaving 185 (A4 203).

| Column | Region | Height |
| --- | --- | --- |
| Left, 122 (A4 117) | Skills: label, two columns of 9 rows at 6 mm. A row is marks 3 + 3 and gaps 3, name 29, ability 8, total 8 = 54, so 114 with the gutter | 59 |
| | Attacks: label, header, 5 rows | 40 |
| | Features: two columns of cards 58 mm wide (A4 55.5). A card is 9 mm, plus 6 per row of uses, plus 4.4 per line: 22 to 37 mm. Holds 4 to 6 | 78 (A4 96) |
| Right, 62 | AC, Initiative, Speed, Proficiency Bonus, Passive Perception, HP maximum: 2 × 3 boxes, 29 × 15 (two-line labels need the extra 3 mm) | 51 |
| | Current and temporary HP, pencil boxes 29 × 18 | 23 |
| | Hit Point Dice: the dice, then two rows of ten boxes (58.5 mm wide) | 19.5 |
| | Death saves, 2 × 3 boxes; Heroic Inspiration, one box | 25 |
| | Training and languages, 8 lines (A4 11) | 53 |

Left: 59 + 40 + the rest for features (about 72 on letter) and gaps. Right: the stat boxes, hit points, dice and death saves, and training takes what is left (eight ruled lines on letter). A4's extra 18 mm goes to features and training. Features and training measure the room they are given, so a change in the header or the stat boxes needs no retyped budget.

Page 2: spellcasting band 36 (three 29 × 12 boxes labelled Ability, Spell save DC and Attack bonus under the Spellcasting label, with "Spell slots" and its instruction in the space to their right; nine slot cells 21.1 mm wide, A4 20.5, each a 2 × 2 box group and a count), gap 4, middle 118 (A4 136), gap 4, notes about 80, the attribution in a 9 mm footer. That is 254 (A4 272).

| Region | Holds |
| --- | --- |
| Middle left: spells, label, header, rows of mark 3, level 6, name 58, notes 46 = 114.5 mm | 18 rows (A4 21) |
| Middle right: coins, one strip of five boxes under their abbreviations (17.5 mm), then equipment rows | 15 rows (A4 18) |
| Notes: two balanced columns of 92 mm (A4 89.5), 6 mm gutter, ragged right; ruled write-in lines fill what typed notes leave | about 70 characters a line, 32 lines, 2,200 characters |

**Portrait** (the owner's addition of Dec 24). When `portrait` is filled, it stands at the right end of the notes region on page 2, beside the backstory and appearance it belongs with: a 56 × 75 mm frame (3:4) on both papers, with the ledger's hairline. The picture fills the frame, cropped from the centre and never stretched. Notes then set in two columns beside it, 61 mm each on letter and 58.5 mm on A4, 6 mm gutters, about 1,500 characters before they run on to page 3. Beside the portrait the notes area takes the frame's height and its write-in lines stand on the frame's foot, so the last rule meets the foot of the frame; the spare room, under one line, goes between the typed notes and the first write-in line. Spells, coins and equipment do not move. With no portrait, nothing marks its absence, and the blank form prints none. As built: tall (1:3), wide (12:5) and tiny (45 × 60 px) pictures all fill the frame from the centre and keep a centred face, on both papers; a tiny one prints soft, as any upscaled picture does, and nothing warns about resolution, since the plate cannot read a picture's pixel size. With long notes the portrait still stands on page 2 and the overflow sets full width on page 3.

The same picture prints on page 1 as a 20 mm square token before the name, cut close about the head (1.35 times, centred a little above the picture's middle), as a miniature marks the character at the table; the name's cell gives it the width. Where the notes region is taller than the frame, on a sheet with no spells, write-in lines run on under it.

**A character who casts no spells.** Once a class is typed, with no spellcasting ability, spell or slot, page 2 drops the spellcasting band and the spell rows: the coins run across the page under their full names, equipment takes two columns of 12 lines, and the notes take the rest. With no class typed, the blank included, the page keeps its spell rows, since the pencilled character may cast.

**Notes columns.** Notes set ragged right, unhyphenated, since a justified 58 to 92 mm column opens rivers and an unbreakable address spreads its line. The two columns are made by the same split that finds page 2's end: the first column takes as much as fits in the least height that leaves the second no taller, so the height of each column is measured, and the write-in lines start directly under the taller one (the first rule one write-in line below the last typed line). A word or address that is wider than its column, between the breaks it allows itself (after a hyphen, dash or slash before a letter), is set smaller until its widest piece fits, every character kept and no break added, and the notes warn, quoting it ("“Donaudampfschifffahrtsgesellschaftskapitänswitwe” is wider than a column of the notes, so it prints smaller to fit…"). So nothing runs into the next column or off the page, and the address copies out as typed. Typst also breaks a web address after its dots, which this measure does not count, so such an address may print a little smaller than it need; it never overruns. Words under 14 characters fit any column at full size and are not measured. Inside a list, a numbered list or a quote the line is narrower by its indent, and a list's words are fitted to a list nested one deep, since a rule cannot tell how deep it stands; a word in a list nested deeper still could overrun by that extra indent.

What gives way: notes that miss page 2 are split there, between paragraphs or, where a paragraph straddles the page, between words. Page 2's two columns then each fill to the "Continued on page 3" line, so they end level, and the rest sets under "Notes, continued" in two full-width balanced columns, so page 3 is never narrowed by the portrait. A page or column that already holds a paragraph never ends on a single line of the next. Spells past page 2's rows come first on page 3, under "Spells, continued": page 2's last row gives way to the "Continued on page 3" line, and the rest sets in two columns of the same rows, read down the first and then the second. Features that miss the front follow under "Features and traits, continued" in three balanced columns, each card whole and in order. A front column that a card missed still fills its leftover room with ruled empty cards (at least 15 mm each, a name line and room under it); where less than that is left, the column's last card stretches to the foot, so no hole is left above the turn or under a short column. Each overflowing area ends with a "Continued on page" line that names the page its rest prints on, page 4 where long spells and notes fill page 3. Page 3 is its own sheet, so pages 1 and 2 stay duplex. Attacks and equipment are capped by the page (5 attacks, 15 items): a row past the cap does not print, and the validator's warning names it at the field. A cell's text is set smaller, down to 7 pt, before it would wrap, and warns past that; it then stays on its one line, cut at the last character that fits and ended with an ellipsis, so it never climbs into the row above or its neighbour ("Ammunition, heavy, two…"). The header's and identity band's entries do the same below 7.5 pt, and so does a feature name with a word too long for its card (a name with spaces wraps). The cut text is what copies out of the PDF; the warning at the field says to shorten it.

**Accessibility.** The name is the level 1 heading and PDF title (on the blank, the "Character name" label is); region labels are level 2; tags follow the budget's order. The attribution is in the page footer, a PDF artifact, so its addresses print as text, not links (PDF/UA forbids links in artifacts), and an address never breaks inside.

## The blank

A **paper form** for pencil. Computed boxes print empty; abilities, saves and skills always print in full. Every list pads to its foot with write-in lines, on filled documents too, since the sheet is pencilled at the table; features fill their area with ruled empty cards; training and notes print ruled lines at 7.5 mm. Hit Point Dice print Dice and Spent write-ins. Unanswered slot counts print four boxes and a write-in total; once any count is typed, untyped levels print a dash.

## Paper

`us_letter` (default) and `a4`. Two pages, duplex.

## Fonts and scripts

Alegreya Sans (SIL OFL 1.1, no Reserved Font Name), six static instances from google/fonts, whole and unmodified. Tested at build with a name in each script: Greek, polytonic included ("Ἀλεξάνδρα Παπαδάκη"), and Cyrillic ("Людмила Соколова") print in every weight the sheet uses, the ExtraBold name included; Japanese ("山田 花子") draws `typst::missing_glyph` and prints nothing for the missing characters. The minus, ×, en dash and curly quotes are in the face.

## Example

Odile Marsh, a human Wizard 5, background "Canal archivist": Str 8, Dex 14, Con 13, Int 17, Wis 12, Cha 10; saves Int and Wis; skills Arcana, History, Insight, Investigation and Religion (two from the class, two from the background and one from the Human's Skillful). The plate prints Proficiency Bonus +3, Int save +6, Wis save +4, Arcana +6, passive Perception 11, initiative +2, spell save DC 14, spell attack +6, five Hit Dice boxes. Typed: AC 12, speed 30, HP maximum 27, "5d6", slots 4, 3, 2, fifteen spells (the four cantrips, nine prepared spells as the Wizard table gives at level 5, and two rituals left unprepared for Ritual Adept; the other six spells of her 17-spell book are left off, so the example stays on two pages, and `spellbook.md` shows a whole book), one feature (the example shows one card of each kind; `full.md` has four), a canal-boat kit, three paragraphs of backstory. Expertise in History (from Scholar) prints History +9. No portrait, so page 2 shows the full notes area.

## Showcase

`showcase.md` is Odile with every part in use: the portrait, five attacks, six features, a full kit and notes. The example can hold one feature and no picture. The portrait (`images/odile.png`) is drawn for this gallery by `images/draw-portrait.py`.

## Fixtures

`no_spells` (`minimal` with a portrait, gear and notes, for page 2's layout without spells), `minimal` (a level 1 Dwarf Fighter, no spells or cards: HP maximum 13, the Fighter's 10 + Con modifier (+2), plus 1 for Dwarven Toughness), `unlevelled` (scores, saves, skills and a spellcasting ability with no level: unticked rows show the bare modifier, ticked rows, Proficiency Bonus and the spell numbers print empty, and Hit Point Dice print the write-ins), `maximal` (every text at its cap, level 20, every save and skill with Expertise, three classes, twelve items, twelve cards, the first with 20 uses, eight paragraphs: three pages), `a4` (the same on A4, with the schema's 80 spells and 15 items: four pages), `spellbook` (Odile at level 10 with her whole book, 34 spells, on letter), `full` (the example with four features), `pencil` (`full` with `pencil_totals`), `portrait` and `portrait-a4` (`full` with `images/portrait.png`, a picture drawn for this gallery by `fixtures/images/portrait.py`, which reproduces it byte for byte; `fixtures/images/README` records its origin and MIT-0 licence).

**Left as they are.** The "Spell slots" heading stays beside the three spellcasting boxes, though the strip it heads starts at the margin: a heading line of its own above the strip costs about 4.5 mm, and letter's page 2 has none to give, since with a portrait the 75 mm frame already takes all of the notes' height. Size, an Exhaustion track and attunement slots are not carried: the first and last would be new stored fields beyond the approved set (attunement can be noted in an item's line), and six Exhaustion boxes would take a line from training on letter; each could come in a later version without breaking stored sheets.

## What Word cannot hold

- The page grid. Word does not hold page 1's fixed-height bands, so in LibreOffice page 1 breaks after the abilities band and the sheet runs to four pages, the notes' write-in lines spilling onto the last. Everything prints, in order, and reads as the same sheet; Word proper was not tried.
- `docx::font_weight_flattened`: Word shows Alegreya Sans's Regular as Medium and Bold as ExtraBold.
- The portrait token reaches Word as a picture already cropped (`docx::rasterized`).
- The score tabs keep their oxblood fill, but their figures sit off centre in LibreOffice.

## Fields no click reaches

`pencil_totals` (it empties boxes, so it prints nothing to click), `paper` (it sets the page), and a cantrip's `prepared` (a cantrip's row prints no box, since the tick means nothing there; `check` lists the example's four cantrips, `spells[0]` to `spells[3]`). Every computed box claims its inputs: a modifier its score, a save its matrix row, a skill total its row, Proficiency Bonus and the Hit Dice boxes `level`, initiative `dexterity`, passive Perception `skills.perception`, the spell numbers `spellcasting_ability`, each slot cell its level.

## Sources

- https://www.dndbeyond.com/srd
- https://media.dndbeyond.com/compendium-images/srd/5.2/SRD_CC_v5.2.1.pdf
- https://creativecommons.org/licenses/by/4.0/legalcode
- https://github.com/google/fonts/tree/main/ofl/alegreyasans
