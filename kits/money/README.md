# The money kit

Amounts, quantities and percentages as strings, for the nineteen currencies of the gallery's `currency` enum. It is a utility: it has no typeface, no colour and no layout, so any quill or kit uses it beside its own design.

The kit is a Typst package, `money-kit`, under `package/`. A quill takes it by naming it in `provenance.yaml` (`kits: [recognition, money]`) and running `npm run kits`; another kit takes it by writing `uses: [money]` in its `kit.yaml`. A plate over the billing kit imports only that kit, which hands on all four functions.

```typst
#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/money-kit:0.1.0" as money-kit

#let d = qm.data
#let money = money-kit.money.with(currency: d.currency)

#qm.region("price", money(d.price, whole: true))
```

Each function returns a string, so wrap it in `qm.region`: a click on the page then opens the field. `qm.ink(d, "price")` prints the bare number. Each returns `none` for a blank `number?`, so an answer nobody gave prints nothing, and zero prints as zero.

## The four functions

**`money(x, currency: "USD", style: "en", exact: false, whole: false, symbol: true)`** prints an amount in the currency's major unit.

| Call | Prints |
| --- | --- |
| `money(1234.5)` | `$1,234.50` |
| `money(1234.5, currency: "EUR", style: "continental")` | `1.234,50 €` |
| `money(1234.5, currency: "CHF", style: "swiss")` | `CHF 1’234.50` |
| `money(1234.5, currency: "CHF", style: "plain", symbol: false)` | `1 234.50`, the amount of a Swiss payment part |
| `money(1234.5, currency: "JPY")` | `¥1,235` |
| `money(1234.5, currency: "SEK")` | `SEK 1,234.50`; `1.234,50 kr` in the continental style |
| `money(-80)` | `−$80.00`, with a true minus sign |
| `money(95000, whole: true)` | `$95,000`, for a salary, a gift or a menu; `money(13.5, whole: true)` is still `$13.50` |
| `money(0.00125, exact: true)` | `$0.00125`: a unit rate keeps up to six decimal places |

**`quantity(x, style: "en")`** prints a whole number whole and a fraction to at most six places: `14.5`, or `14,5`.

**`percent(x, style: "en")`** prints `8.875%`, or `19 %` in a trailing style. `x` is the percentage itself, not a fraction of one.

**`round-money(x, currency: "USD")`** returns a number, not a string: `x` rounded to the currency's minor unit, half away from zero. Round each figure of a column with it before adding them, and the column adds up as printed.

## Currencies

`USD`, `EUR`, `GBP`, `CAD`, `AUD`, `NZD`, `CHF`, `JPY`, `CNY`, `INR`, `SGD`, `HKD`, `MXN`, `BRL`, `SEK`, `NOK`, `DKK`, `PLN`, `ZAR`. JPY has no minor unit; the rest have two decimal places. A code outside the list prints itself before the number, with two places.

- `$` and `¥` are the symbols of several currencies and print bare. Name the code once on the page, as in "Amount due · CAD".
- CHF and INR print their codes: CHF has no symbol, and few open typefaces carry `₹`.
- SEK, NOK, DKK and PLN print the code before a number and `kr` or `zł` after one, since those symbols are only ever written after it.

Copy the enum with its order, its default and its description from `quills/invoice/0.1.0/Quill.yaml`.

## Styles

| Style | Prints |
| --- | --- |
| `en` | `$1,234.50` |
| `continental` | `1.234,50 €`, the currency after the number |
| `swiss` | `CHF 1’234.50` |
| `plain` | `CHF 1 234.50` |

A dictionary of any of `group`, `decimal` and `trailing` is a style of the plate's own, over those of `en`: `money(1234.5, currency: "BRL", style: (group: ".", decimal: ","))` prints `R$1.234,50`. Every space the kit prints is a no-break space; use `sym.space.nobreak` for a `group` of your own.

## Large numbers

A number too large for a float to hold exactly, about 9 × 10¹⁵ minor units, prints grouped with zeros for the places it has lost rather than stopping the render. This holds for all four functions, and `quantity` and `percent` drop decimal places as a number grows past what they can hold. Bound the field in the schema, as the invoice bounds `rate` and `quantity`.
