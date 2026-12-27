# document :: Juniper \& Rye

~~~yaml
$quill: menu@0.1
subtitle: Weekend brunch, 9 am to 2 pm
price_style: with_symbol
sections:
  - title: From the oven
    note: All pastries are baked here each morning.
    dishes:
      - name: Cardamom bun
        price: 4.5
        marks: {vegetarian: true}
      - name: Rye sourdough toast
        description: Cultured butter and a choice of marmalade or honey
        price: 6
        marks: {vegetarian: true}
      - name: Pecan sticky roll
        description: Brown sugar caramel and toasted pecans
        price: 5.25
        marks: {vegetarian: true, contains_tree_nuts: true}
  - title: Plates
    dishes:
      - name: Soft scrambled eggs
        description: Chives, crème fraîche and rye toast
        price: 14
        marks: {vegetarian: true}
      - name: Smoked trout hash
        description: Crisp potatoes, pickled shallot, dill and a fried egg with a runny yolk
        price: 18
        marks: {gluten_free: true, raw_or_undercooked: true}
      - name: Huevos rancheros
        description: Black beans, salsa roja, avocado and two eggs on corn tortillas
        price: 16
        marks: {vegetarian: true, gluten_free: true, spicy: true}
      - name: Buckwheat pancakes
        description: Whipped ricotta, roasted pears and maple syrup
        price: 15
        marks: {vegetarian: true, gluten_free: true}
  - title: To drink
    dishes:
      - name: Drip coffee
        description: Refilled while you stay
        price: 3.5
        marks: {vegan: true}
      - name: Fresh orange juice
        price: 6
        marks: {vegan: true}
note: |
  An 18% service charge is added for parties of eight or more.
venue:
  address: |
    9 Orchard Lane
    Wellsbury, VT 05601
  phone: (570) 555-0164
  website: juniperandrye.example
  hours: Sat–Sun, 9 am–2 pm
~~~

Please tell us about any allergy before you order.
