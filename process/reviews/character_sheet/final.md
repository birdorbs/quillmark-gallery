# character_sheet: final review

Counts: Must fix 0, Should fix 3, Polish 4. No earlier review of this quill exists under `/home/user/reviews/` or `process/reviews/`, so nothing could be checked for coming back.

A level 3 Dwarf Fighter and a level 20 three-class character, written from the schema alone, computed right throughout. My documents are in `/home/user/scratch/final/character_sheet/`.

## Must fix

None.

## Should fix

1. **A higher-level caster's spells do not fit, and the surplus does not print.** `cleric.md` types 28 spells; 18 print on letter and the last 10 are gone from the sheet, highest levels first. It warns twice, but the only advice is to shorten the list or use A4, which holds 21. By the SRD's own table a level 10 Wizard has 5 cantrips and 15 prepared spells, 20 before any unprepared spellbook entry. Notes and features already continue on page 3; spells should too.
2. **`hit_point_dice` is shorter than the class it goes with.** `class` allows 30 characters so that three classes fit; the brief's own case is "Fighter 3, Rogue 2, Wizard 1". That character's dice, "3d10, 2d8, 1d6", are 14 characters against a `max` of 12, so a correct value warns (`cleric.md`). It prints whole at full size, as does "10d12, 6d8, 4d6" at 15 (`cut.md`). Raise the maximum to at least 15.
3. **The brief says the SRD was not read past p. 25 and is wrong about the example's spellbook.**
   - The PDF now downloads whole. The facts in the next section are confirmed, so the "owner should confirm" passages can go.
   - The brief leaves "the other three spells of a level-5 spellbook" to pencil. That counts 14 and forgets the Evoker's Evocation Savant: two free spells at level 3 and one more on gaining level 3 slots, so 17. The example types 11, so six are missing, and letter has three empty rows.

## Polish

1. Odile is Human, whose Skillful trait gives one more skill. Two from Wizard, two from a background and that one make five; four are ticked. A player who knows the rules may notice.
2. The schema's title is "Character", so the README lists the quill as "Character" while the editor heads it "Character sheet".
3. `maximal` strands the first line of a paragraph at the foot of a column on pages 2 and 3 ("Wilhelmina learned the river from her grandmother, who piloted grain"). The splitter counts words, not lines, so nothing keeps two together.
4. In Word (LibreOffice) page 1 breaks after the abilities and the sheet runs to four pages. The brief says so; the form does not.

## The open point: a value cut with an ellipsis

I would keep it. In `cut.md` only two kinds of value were cut: rows of capital W at the limit, and "Heavy, two-handed, 150/600 ft", 29 characters where the notes column allows 16. Values a few characters over the limit still printed whole. Each cut warned on its own field. Overprinting the next column would be worse.

## The SRD facts, read in the publisher's PDF

Source: https://media.dndbeyond.com/compendium-images/srd/5.2/SRD_CC_v5.2.1.pdf, 6,031,375 bytes, whole. No transcription was used.

- **Spell slots**: the Wizard table at level 5 is 4 / 3 / 2, with 4 cantrips and 9 prepared spells, as the example has. No level passes 4 in the level 20 row of Bard, Cleric, Druid, Paladin, Ranger, Sorcerer or Wizard; the Warlock reaches 4 at level 17.
- **Coins**: Copper (CP), Silver (SP), Electrum (EP), Gold (GP) and Platinum (PP) Pieces.
- **Wizard**: skill list, Simple weapons, no armor, Ritual Adept, Arcane Recovery (half the level rounded up, none level 6 or higher, once per Long Rest), Scholar (Expertise in one of six skills, History among them), Potent Cantrip. The example and `full` paraphrase them correctly.
- **Dwarven Toughness**: the brief's quotation is exact.
- **Weapons**: Quarterstaff 1d6 Bludgeoning, Versatile (1d8); Dagger 1d4 Piercing, Finesse, Light, Thrown.
- **Spells**: the level of all 15 in the example, and every note beside them.
- **Attribution**: word for word the statement on the SRD's first page.

## What I checked

- **Arithmetic**: every modifier, save, skill, DC, attack and passive score on the example, `maximal`, `mine1` and `mine2` against the formulas. Hit points: 27 (Wizard 5, Con +1), 13 (Dwarf Fighter 1).
- **Looked at**: the example, the blank, all of `maximal` and `a4`, page 1 of `minimal`, `pencil`, `unlevelled` and `full`, page 2 of `portrait` and `portrait-a4`, the form, the Word file, and all pages of `mine1` and `mine2`. The other page of each two-page fixture was not looked at.
- **Gate**: `npm run check -- character_sheet` passes; references `same`. No hidden characters in the references by `pdftotext`.

## For the page-design review

- A character who casts no spells still gets 36 slot boxes and 18 spell rows, most of page 2 (`mine1`, a Fighter). The form's own choice reads "(casts no spells)"; that room could go to equipment and notes.
