~~~yaml
$quill: character_sheet@0.1
name: Odile Marsh
player: Priya Okafor
class: Wizard
level: 5
subclass: Evoker
species: Human
background: Canal archivist
alignment: Neutral Good
portrait:
  src: images/odile.png
  alt: Odile Marsh, a wizard with round spectacles, a quill through her bun and a lamplit wall of books behind her
strength: 8
dexterity: 14
constitution: 13
intelligence: 17
wisdom: 12
charisma: 10
saving_throws:
  intelligence: true
  wisdom: true
skills:
  arcana: true
  history:
    expertise: true
  insight: true
  investigation: true
  religion: true
armor_class: 12
speed: 30
hit_point_maximum: 27
hit_point_dice: 5d6
spellcasting_ability: intelligence
attacks:
  - name: Quarterstaff
    attack_bonus: "+2"
    damage: 1d6 − 1 bludgeoning
    notes: Versatile (1d8)
  - name: Dagger
    attack_bonus: "+5"
    damage: 1d4 + 2 piercing
    notes: Finesse, thrown
  - name: Fire Bolt
    attack_bonus: "+6"
    damage: 2d10 fire
    notes: Cantrip, 120 ft
  - name: Scorching Ray
    attack_bonus: "+6"
    damage: 3 rays, 2d6 fire each
    notes: Level 2, 120 ft
  - name: Fireball
    attack_bonus: DC 14
    damage: 8d6 fire
    notes: Level 3, 150 ft
spells:
  - name: Fire Bolt
    level: 0
    notes: "2d10 fire, 120 ft"
  - name: Light
    level: 0
    notes: "Touch, 1 hour"
  - name: Mage Hand
    level: 0
    notes: "30 ft, 1 minute"
  - name: Mending
    level: 0
    notes: "Touch, 1 minute to cast"
  - name: Detect Magic
    level: 1
    notes: "Ritual, concentration"
  - name: Feather Fall
    level: 1
    prepared: true
    notes: "Reaction, 60 ft"
  - name: Identify
    level: 1
    notes: Ritual
  - name: Mage Armor
    level: 1
    prepared: true
    notes: "AC 13 + Dex, 8 hours"
  - name: Magic Missile
    level: 1
    prepared: true
    notes: "3 darts, 1d4 + 1 force"
  - name: Shield
    level: 1
    prepared: true
    notes: Reaction
  - name: Thunderwave
    level: 1
    prepared: true
    notes: "2d8 thunder, Con save"
  - name: Misty Step
    level: 2
    prepared: true
    notes: "Bonus action, 30 ft"
  - name: Scorching Ray
    level: 2
    prepared: true
    notes: "3 rays, 2d6 fire each"
  - name: Counterspell
    level: 3
    prepared: true
    notes: "Reaction, 60 ft"
  - name: Fireball
    level: 3
    prepared: true
    notes: "8d6 fire, Dex save"
equipment:
  - item: Spellbook (Master Reyl’s)
    quantity: 1
  - item: Quarterstaff, brass-shod
    quantity: 1
  - item: Dagger (letter opener)
    quantity: 1
  - item: Ink bottles, black
    quantity: 2
  - item: Quills
    quantity: 6
  - item: Parchment sheets
    quantity: 10
  - item: Lantern, hooded
    quantity: 1
  - item: Oil flasks
    quantity: 3
  - item: Waxed canvas satchel
    quantity: 1
  - item: Tide ledger, Fenmouth 1–40
    quantity: 1
  - item: Rope (50 feet)
    quantity: 1
  - item: Tin of ginger biscuits
    quantity: 1
training_and_languages: |-
  Armor: none
  Weapons: simple weapons
  Tools: calligrapher’s supplies
  Languages: Common, Draconic, Elvish
  Reads (slowly): Old Fenmouth tally marks
spell_slots:
  level_1: 4
  level_2: 3
  level_3: 2
~~~

Odile grew up on the lock-keeper’s barge at Fenmouth, sorting the canal company’s tide ledgers for a copper a day. When a crate of water-stained grimoires came in as salvage, she read them by lamplight instead of cataloguing them. The third one answered back.

She left with the company’s blessing and a debt: Master Tobin Reyl, who founded the archive, lent her the spellbook she still carries. **She has sworn to return it full.**

*Looks:* tall, stooped from low ceilings, ink on one cheek, a grey canal coat with too many pockets.

*Wants:* the ledger for the year the tide did not come in.

*Fears:* damp.

# feature ::

~~~yaml
name: Arcane Recovery
uses: 1
recharge: Long Rest
~~~

After a Short Rest, regain spent spell slots whose levels add up to 3 or less.

# feature ::

~~~yaml
name: Ritual Adept
~~~

Cast a spell with the Ritual tag straight from the book, without preparing it.

# feature ::

~~~yaml
name: Scholar
~~~

Expertise in History, from six years among the canal company’s ledgers and charters.

# feature ::

~~~yaml
name: Potent Cantrip
~~~

A cantrip that misses, or is saved against, still deals half its damage, but no other effect.

# feature ::

~~~yaml
name: Evocation Savant
~~~

Two Evocation spells free in the book, and one more with each new level of slots.

# feature ::

~~~yaml
name: Resourceful
~~~

Wakes with Heroic Inspiration after a Long Rest. It seldom lasts until lunch.
