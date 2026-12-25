~~~
$quill: menu@0.1
$kind: main
title: The Long Table at Chez Birdorbs Restaurant and Wine Bar
subtitle: A harvest dinner of seven courses, each with a wine from the valley, for forty
held_on: '2027-09-25'
sections:
- title: Raw bar and cold plates from the counter
  note: Each dish in this section is made to order; allow twenty minutes
  choose_one: false
  dishes:
  - name: Oysters from Mill Pond on the half shell, by the half dozen
    description: Shucked to order, with a granita of cider and pickled shallot, grated horseradish, lemon and a smoky hot sauce
    price: 1250.5
    marks: {gluten_free: true, dairy_free: true, spicy: true, raw_or_undercooked: true}
  - name: Slow-roasted heirloom carrots with spiced honey and feta
    description: Brined and roasted over oak, with toasted walnuts, whipped feta, honey, bitter leaves and a salad of soft herbs
    price: 49
    marks: {vegetarian: true, gluten_free: true, contains_tree_nuts: true, spicy: true}
  - name: Hand-rolled tagliatelle, a ragù of pork, veal and porcini
    description: Simmered overnight with red wine, tomato and chilli, then finished with aged cheese, toasted walnuts and torn basil
    price: 50
    marks: {contains_tree_nuts: true, spicy: true}
- title: Small plates for the table to share
  note: Each dish in this section is made to order; allow twenty minutes
  choose_one: false
  sizes: [For the counter, For the table, For half the room, For the whole room]
  dishes:
  - name: Slow-roasted heirloom carrots with spiced honey and feta
    description: Brined and roasted over oak, with toasted walnuts, whipped feta, honey, bitter leaves and a salad of soft herbs
    price: 1250.5
    other_prices: [2400.5, 3600.5, 4800.5]
    marks: {vegetarian: true, gluten_free: true, contains_tree_nuts: true, spicy: true}
  - name: Hand-rolled tagliatelle, a ragù of pork, veal and porcini
    description: Simmered overnight with red wine, tomato and chilli, then finished with aged cheese, toasted walnuts and torn basil
    price: 49
    other_prices: [null, 140, 180]
    marks: {contains_tree_nuts: true, spicy: true}
  - name: Dry-aged rib of beef for two, carved at the table to share
    description: Served rare, with a relish of pickled chilli and crushed peanuts, charred spring onions and a sauce of bone marrow
    price: 50
    marks: {gluten_free: true, dairy_free: true, contains_peanuts: true, spicy: true, raw_or_undercooked: true}
- title: Pasta and grains, made here each morning
  note: Each dish in this section is made to order; allow twenty minutes
  choose_one: true
  dishes:
  - name: Hand-rolled tagliatelle, a ragù of pork, veal and porcini
    description: Simmered overnight with red wine, tomato and chilli, then finished with aged cheese, toasted walnuts and torn basil
    price: 1250.5
    marks: {contains_tree_nuts: true, spicy: true}
  - name: Dry-aged rib of beef for two, carved at the table to share
    description: Served rare, with a relish of pickled chilli and crushed peanuts, charred spring onions and a sauce of bone marrow
    price: 49
    marks: {gluten_free: true, dairy_free: true, contains_peanuts: true, spicy: true, raw_or_undercooked: true}
  - name: Crisp-skinned potatoes with rosemary salt and smoked almonds
    description: Boiled, crushed and fried in olive oil, with pickled chilli, capers and lemon, and a salad of soft herbs from the garden
    price: 50
    marks: {vegan: true, gluten_free: true, dairy_free: true, contains_tree_nuts: true, spicy: true}
- title: From the wood-fired grill and the hearth
  note: Each dish in this section is made to order; allow twenty minutes
  choose_one: false
  dishes:
  - name: Dry-aged rib of beef for two, carved at the table to share
    description: Served rare, with a relish of pickled chilli and crushed peanuts, charred spring onions and a sauce of bone marrow
    price: 1250.5
    marks: {gluten_free: true, dairy_free: true, contains_peanuts: true, spicy: true, raw_or_undercooked: true}
  - name: Crisp-skinned potatoes with rosemary salt and smoked almonds
    description: Boiled, crushed and fried in olive oil, with pickled chilli, capers and lemon, and a salad of soft herbs from the garden
    price: 49
    marks: {vegan: true, gluten_free: true, dairy_free: true, contains_tree_nuts: true, spicy: true}
  - name: Three cheeses with oat crackers, quince and walnut bread
    description: Two from the valley and one from over the hill, with quince paste, pickled grapes and bread baked down the lane
    price: 50
    marks: {vegetarian: true, contains_tree_nuts: true}
- title: Vegetables, salads and sides to share
  note: Each dish in this section is made to order; allow twenty minutes
  choose_one: false
  dishes:
  - name: Crisp-skinned potatoes with rosemary salt and smoked almonds
    description: Boiled, crushed and fried in olive oil, with pickled chilli, capers and lemon, and a salad of soft herbs from the garden
    price: 1250.5
    marks: {vegan: true, gluten_free: true, dairy_free: true, contains_tree_nuts: true, spicy: true}
  - name: Three cheeses with oat crackers, quince and walnut bread
    description: Two from the valley and one from over the hill, with quince paste, pickled grapes and bread baked down the lane
    price: 49
    marks: {vegetarian: true, contains_tree_nuts: true}
  - name: Warm chocolate fondant with salted caramel and vanilla ice
    description: Baked to order and left soft in the middle, with a brittle of peanuts and hazelnuts and flaky salt from the coast
    price: 50
    marks: {vegetarian: true, contains_tree_nuts: true, contains_peanuts: true, raw_or_undercooked: true}
format:
  value: page
  layout: two_columns
currency: USD
price_style: with_symbol
raw_food_advisory: us_food_code
note: 'A service charge of 20% is added to every bill and shared among the whole team, kitchen included.

  Prices include sales tax. The menu changes with the season and with what the farms send us.

  We cannot promise that any dish is free of every allergen; please ask before you order.

  '
paper: us_letter
venue:
  name: The Barn at Fernhill Farm, by the old mill pond on the county road
  logo:
    src: images/wordmark.png
    alt: Chez Birdorbs
  address: '41 Mill Pond Road, at the end of the gravel lane past the orchard

    Millbrook Falls, NY 12534

    '
  phone: (518) 555-0137 · bookings and events
  website: chez-restaurant-and-wine-bar.birdorbs.example/harvest
  hours: Wednesday to Sunday, from 5 pm until the last table leaves
~~~

Welcome to the Long Table. Tonight’s dinner follows the harvest from the first oysters of the season to the last of the orchard’s plums, and each course comes with a wine chosen to go with it. Please tell us about any allergy, or anything you do not eat, before the first course is served.
