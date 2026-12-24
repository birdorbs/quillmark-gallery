// The payment code of EPC069-12: a SEPA credit transfer as the lines of text a banking app reads.

#import "@local/billing-kit:0.1.0" as kit

// How many characters an IBAN has in each country of the SEPA schemes.
#let _lengths = (
  AD: 24, AL: 28, AT: 20, BE: 16, BG: 22, CH: 21, CY: 28, CZ: 24, DE: 22, DK: 18, EE: 20, ES: 24, FI: 18, FR: 27,
  GB: 22, GI: 23, GR: 27, HR: 21, HU: 28, IE: 22, IS: 26, IT: 27, LI: 21, LT: 20, LU: 20, LV: 21, MC: 27, MD: 24,
  ME: 22, MK: 19, MT: 31, NL: 18, NO: 15, PL: 28, PT: 25, RO: 24, RS: 22, SE: 24, SI: 19, SK: 24, SM: 27, VA: 22,
)

// Outside the European Economic Area a transfer needs the bank's BIC.
#let _outside-eea = ("AD", "AL", "CH", "GB", "GI", "MC", "MD", "ME", "MK", "RS", "SM", "VA")

#let _least = 0.01
#let _most = 999999999.99
#let _name-room = 70

/// What is wrong with an account number read by `kit.iban`, in words for the person typing it.
#let iban-fault(account) = {
  if not account.valid or account.text.len() != _lengths.at(account.country, default: account.text.len()) {
    "This IBAN is mistyped: its check digits or its length do not match. Copy it again from your bank."
  } else if account.country not in _lengths {
    "This IBAN is from a country outside SEPA, so the page prints no payment code."
  }
}

/// What is wrong with a BIC, for an account read by `kit.iban`.
#let bic-fault(bic, account) = {
  if bic == "" {
    if account.country in _outside-eea { "A bank in this IBAN's country needs its BIC too. Without it the page prints no payment code." }
  } else if bic.find(regex("^[A-Z]{6}[0-9A-Z]{2}([0-9A-Z]{3})?$")) == none {
    "A BIC has 8 or 11 letters and digits, such as AAAADEBBXXX. Copy it again from your bank."
  }
}

/// Whether the code can hold a payment of `amount` to `name`.
#let payable(name, amount, currency) = (
  currency == "EUR" and amount >= _least and amount <= _most and name != "" and name.clusters().len() <= _name-room
)

/// The code's lines: version 002, UTF-8, the invoice's number as the text the payer sends. The
/// purpose and the structured reference stay empty, and the last line that says something ends it.
#let payload(name, account, bic, amount, message) = {
  let figure = "EUR" + kit.money(amount, symbol: false, style: (group: ""))
  let lines = ("BCD", "002", "1", "SCT", bic, name, account.text, figure, "", "", message)
  while lines.last() == "" { let _ = lines.pop() }
  lines.join("\n")
}
