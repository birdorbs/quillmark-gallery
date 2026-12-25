~~~
$quill: menu@0.1
$kind: main
title: Birdorbs Pizza
subtitle: Eat in or take away
format:
  value: page
  layout: two_columns
sections:
  - title: Pizza
    sizes: [Small, Medium, Large]
    dishes:
      - name: Margherita
        description: Tomato, fresh mozzarella and basil
        price: 11
        other_prices: [17, 22]
        marks: {vegetarian: true}
      - name: Pepperoni
        description: Cup-and-char pepperoni, mozzarella and oregano
        price: 13
        other_prices: [19, 25]
      - name: Mushroom and leek
        description: Roasted mushrooms, leeks, fontina and thyme
        price: 13
        other_prices: [19, 25]
        marks: {vegetarian: true}
      - name: Hot honey sausage
        description: Fennel sausage, pickled chilli and hot honey
        price: 14
        other_prices: [20.5, 26.5]
        marks: {spicy: true}
      - name: Clam pie
        description: Littleneck clams, garlic, lemon and parsley
        other_prices: [21, 27]
      - name: Garden, no cheese
        description: Tomato, peppers, olives and red onion
        price: 12
        other_prices: [18, 23]
        marks: {vegan: true, dairy_free: true}
  - title: To share
    dishes:
      - name: Garlic knots
        description: Six, with warm tomato sauce
        price: 7
        marks: {vegetarian: true}
      - name: House salad
        description: Romaine, chickpeas and red wine vinaigrette
        price: 9
        marks: {vegan: true, gluten_free: true}
  - title: Wine
    note: All from growers we have visited.
    sizes: [Glass, Bottle]
    dishes:
      - name: Muscadet
        description: Salt and lemon
        price: 12
        other_prices: [46]
      - name: Cabernet Franc
        description: Green herbs and plum
        price: 13
        other_prices: [50]
      - name: Nebbiolo
        description: Roses and tar
        other_prices: [78]
  - title: Soft drinks
    dishes:
      - name: Lemonade
        price: 4
      - name: Root beer
        price: 4
note: |
  Ask us which pizzas come on a gluten-free base.
~~~

Please tell us about any allergy before you order.
