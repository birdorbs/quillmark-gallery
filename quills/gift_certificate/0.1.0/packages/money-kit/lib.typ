// The money kit: amounts, quantities and percentages as strings. It has no design of its own.
// A name that opens with an underscore is the kit's own, and no plate calls it.

#let _minus = "−"
#let _nbsp = "\u{00A0}"

// Each currency's symbol and the decimal places of its minor unit. A symbol several
// currencies share is printed bare; the page names the code once, beside its headline figure.
// `leading` is what stands before the number where the symbol itself is only ever written after.
#let _currencies = (
  USD: (symbol: "$", decimals: 2),
  EUR: (symbol: "€", decimals: 2),
  GBP: (symbol: "£", decimals: 2),
  CAD: (symbol: "$", decimals: 2),
  AUD: (symbol: "$", decimals: 2),
  NZD: (symbol: "$", decimals: 2),
  CHF: (symbol: "CHF", decimals: 2),
  JPY: (symbol: "¥", decimals: 0),
  CNY: (symbol: "¥", decimals: 2),
  INR: (symbol: "INR", decimals: 2),
  SGD: (symbol: "$", decimals: 2),
  HKD: (symbol: "$", decimals: 2),
  MXN: (symbol: "$", decimals: 2),
  BRL: (symbol: "R$", decimals: 2),
  SEK: (symbol: "kr", leading: "SEK", decimals: 2),
  NOK: (symbol: "kr", leading: "NOK", decimals: 2),
  DKK: (symbol: "kr", leading: "DKK", decimals: 2),
  PLN: (symbol: "zł", leading: "PLN", decimals: 2),
  ZAR: (symbol: "R", decimals: 2),
)

// How a number is written: `en` 1,234.50, `continental` 1.234,50, `swiss` 1’234.50,
// `plain` 1 234.50 (the amount of a Swiss payment part). `trailing` puts the currency after
// the number, as in 1.234,50 €. Wherever a style is named, a dictionary of any of these three
// keys serves as well, over those of `en`.
#let _styles = (
  en: (group: ",", decimal: ".", trailing: false),
  continental: (group: ".", decimal: ",", trailing: true),
  swiss: (group: "’", decimal: ".", trailing: false),
  plain: (group: _nbsp, decimal: ".", trailing: false),
)

// Above this a float no longer holds every whole number, and `int` soon refuses it.
#let _exact-limit = 9e15

// Whether x in units of 1/scale can be counted exactly. The product is a float, since an integer
// one stops the render where it overflows.
#let _exact(x, scale) = float(calc.abs(x)) * scale < _exact-limit

#let _marks(style) = if type(style) == dictionary { _styles.en + style } else { _styles.at(style) }

#let _decimals-of(currency) = _currencies.at(currency, default: (decimals: 2)).decimals

// A float one millionth of a unit short of a half rounds as the half it stands for.
#let _round-half-up(x) = int(calc.round(calc.abs(x) + 1e-6))

/// An amount rounded to the currency's minor unit, half away from zero, for sums that must
/// add up as printed. `none` for a blank amount.
#let round-money(x, currency: "USD") = {
  if x == none { return }
  let scale = calc.pow(10, _decimals-of(currency))
  if not _exact(x, scale) { return x }
  let rounded = _round-half-up(x * scale) / scale
  if x < 0 { -rounded } else { rounded }
}

// The digits of |x| at a fixed count of decimal places, grouped in threes.
#let _digits(x, places, style) = {
  let marks = _marks(style)
  let scale = calc.pow(10, places)
  let exact = _exact(x, scale)
  let minor = if exact { _round-half-up(x * scale) } else { 0 }
  let whole = if exact { str(calc.quo(minor, scale)) } else { str(calc.round(calc.abs(x))).split(".").first() }
  let groups = ()
  while whole.len() > 3 {
    groups.insert(0, whole.slice(whole.len() - 3))
    whole = whole.slice(0, whole.len() - 3)
  }
  groups.insert(0, whole)
  let fraction = str(calc.rem(minor, scale))
  groups.join(marks.group) + if places > 0 { marks.decimal + "0" * (places - fraction.len()) + fraction }
}

// The fewest decimal places, from `least` to `most`, that write x as it rounds at `most`.
#let _places-of(x, least, most) = {
  let places = most
  while places > least and not _exact(x, calc.pow(10, places)) { places -= 1 }
  if not _exact(x, calc.pow(10, places)) { return places }
  let minor = _round-half-up(x * calc.pow(10, places))
  while places > least and calc.rem(minor, 10) == 0 {
    minor = calc.quo(minor, 10)
    places -= 1
  }
  places
}

#let _sign(x, number) = if x < 0 and number.find(regex("[1-9]")) != none { _minus }

/// An amount as a string: `$1,234.50`, `1.234,50 €`, `CHF 1’234.50`, `¥1,235`, `−$80.00`.
/// A symbol of two letters or more stands apart from the number: `CHF −80.00`, `SEK 80.00`.
/// `exact: true` keeps up to six decimal places where the amount has them, for a unit rate.
/// `whole: true` leaves off the decimal places of a whole amount: `$95,000`, `$13.50`.
/// `symbol: false` prints the number alone. `none` for a blank amount.
#let money(x, currency: "USD", style: "en", exact: false, whole: false, symbol: true) = {
  if x == none { return }
  let entry = _currencies.at(currency, default: (symbol: currency, decimals: 2))
  let marks = _marks(style)
  let places = if exact { _places-of(x, entry.decimals, 6) } else { entry.decimals }
  if whole and _places-of(x, 0, places) == 0 { places = 0 }
  let number = _digits(x, places, style)
  let sign = _sign(x, number)
  let mark = if marks.trailing { entry.symbol } else { entry.at("leading", default: entry.symbol) }
  if not symbol or mark == "" {
    sign + number
  } else if marks.trailing {
    sign + number + _nbsp + mark
  } else if mark.find(regex("^\p{L}{2,}$")) != none {
    mark + _nbsp + sign + number
  } else {
    sign + mark + number
  }
}

/// A quantity as a string: whole where it is whole, else up to six decimal places.
/// `none` for a blank number.
#let quantity(x, style: "en") = {
  if x == none { return }
  let number = _digits(x, _places-of(x, 0, 6), style)
  _sign(x, number) + number
}

/// A percentage as a string: `8.875%`, or `19 %` in a trailing style.
/// `none` for a blank number.
#let percent(x, style: "en") = {
  if x == none { return }
  quantity(x, style: style) + if _marks(style).trailing { _nbsp } + "%"
}
