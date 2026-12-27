~~~yaml
$quill: character_sheet@0.1
name: Odile Marsh
player: Priya Okafor
class: Wizard
level: 10
subclass: Evoker
species: Human
background: Canal archivist
alignment: Neutral Good
strength: 8
dexterity: 14
constitution: 14
intelligence: 20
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
hit_point_maximum: 62
hit_point_dice: 10d6
spellcasting_ability: intelligence
attacks:
  - name: Quarterstaff
    attack_bonus: "+3"
    damage: 1d6 − 1 bludgeoning
    notes: Versatile (1d8)
  - name: Dagger
    attack_bonus: "+6"
    damage: 1d4 + 2 piercing
    notes: Finesse, thrown
  - name: Fire Bolt
    attack_bonus: "+9"
    damage: 2d10 fire
    notes: Cantrip, 120 ft
spells:
  - { name: Fire Bolt, level: 0, notes: "2d10 fire, 120 ft" }
  - { name: Light, level: 0 }
  - { name: Mage Hand, level: 0 }
  - { name: Mending, level: 0 }
  - { name: Prestidigitation, level: 0 }
  - { name: Detect Magic, level: 1, notes: "Ritual, concentration" }
  - { name: Feather Fall, level: 1, prepared: true, notes: "Reaction, 60 ft" }
  - { name: Find Familiar, level: 1, notes: "Ritual, 1 hour" }
  - { name: Identify, level: 1, notes: "Ritual" }
  - { name: Mage Armor, level: 1, prepared: true, notes: "AC 13 + Dex, 8 hours" }
  - { name: Magic Missile, level: 1, prepared: true, notes: "3 darts, 1d4 + 1 force" }
  - { name: Shield, level: 1, prepared: true, notes: "Reaction" }
  - { name: Thunderwave, level: 1, notes: "2d8 thunder, Con save" }
  - { name: Darkvision, level: 2, notes: "Touch, 8 hours" }
  - { name: Magic Mouth, level: 2, notes: "Ritual" }
  - { name: Misty Step, level: 2, prepared: true, notes: "Bonus action, 30 ft" }
  - { name: Scorching Ray, level: 2, prepared: true, notes: "3 rays, 2d6 fire each" }
  - { name: Shatter, level: 2, notes: "3d8 thunder, Con save" }
  - { name: Web, level: 2, prepared: true, notes: "Concentration, 60 ft" }
  - { name: Counterspell, level: 3, prepared: true, notes: "Reaction, 60 ft" }
  - { name: Dispel Magic, level: 3, prepared: true, notes: "120 ft" }
  - { name: Fireball, level: 3, prepared: true, notes: "8d6 fire, Dex save" }
  - { name: Fly, level: 3, prepared: true, notes: "Concentration, touch" }
  - { name: Sending, level: 3 }
  - { name: Arcane Eye, level: 4, notes: "Concentration, 30 ft" }
  - { name: Dimension Door, level: 4, prepared: true, notes: "500 ft" }
  - { name: Fire Shield, level: 4, notes: "10 minutes" }
  - { name: Greater Invisibility, level: 4, notes: "Concentration, touch" }
  - { name: Ice Storm, level: 4, prepared: true, notes: "300 ft, Dex save" }
  - { name: Cone of Cold, level: 5, prepared: true, notes: "8d8 cold, Con save" }
  - { name: Legend Lore, level: 5, notes: "10 minutes to cast" }
  - { name: Telekinesis, level: 5, prepared: true, notes: "Concentration, 60 ft" }
  - { name: Teleportation Circle, level: 5, notes: "1 minute to cast" }
  - { name: Wall of Force, level: 5, notes: "Concentration, 120 ft" }
equipment:
  - item: Spellbook (Master Reyl’s)
    quantity: 1
  - item: Quarterstaff
    quantity: 1
  - item: Dagger
    quantity: 1
  - item: Ink bottle and quills
    quantity: 1
  - item: Parchment sheets
    quantity: 10
  - item: Lantern, hooded
    quantity: 1
  - item: Oil flasks
    quantity: 3
  - item: Waxed canvas satchel
    quantity: 1
training_and_languages: |-
  Armor: none
  Weapons: simple weapons
  Tools: calligrapher’s supplies
  Languages: Common, Draconic, Elvish
spell_slots:
  level_1: 4
  level_2: 3
  level_3: 3
  level_4: 3
  level_5: 2
~~~

Odile grew up on the lock-keeper’s barge at Fenmouth, sorting the tide ledgers of the canal company for a copper a day. When a crate of water-stained grimoires came in as salvage, she read them by lamplight instead of cataloguing them, and the third one answered back.

She left with the company’s blessing and a debt she means to repay: the archive’s founder, Master Tobin Reyl, lent her the spellbook she still carries. She keeps a list of every magical text she has seen, where it lies now and who holds it.

Tall and stooped from years under low ceilings, ink on her cuffs, a grey canal-boat coat with too many pockets. Speaks softly and writes everything down.

# feature ::

~~~yaml
name: Arcane Recovery
uses: 1
recharge: Long Rest
~~~

After a Short Rest, regain spent spell slots whose levels add up to no more than half your Wizard level, rounded up, none of them level 6 or higher.

# feature ::

~~~yaml
name: Ritual Adept
~~~

Cast any spell in your spellbook that has the Ritual tag as a Ritual without preparing it, reading it from the book as you cast.

# feature ::

~~~yaml
name: Scholar
~~~

Expertise in History, from six years among the canal company’s ledgers and charters.

# feature ::

~~~yaml
name: Potent Cantrip
~~~

When a creature succeeds on its save against your cantrip, or your cantrip’s attack misses it, it still takes half the cantrip’s damage, but no other effect.
