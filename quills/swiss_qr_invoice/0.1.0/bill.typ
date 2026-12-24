// The data of a QR-bill: what the Swiss QR Code holds, and what is wrong with it. Written to the
// Swiss Implementation Guidelines for the QR-bill, version 2.4, in force since 14 November 2026;
// the numbers in the comments are its chapters.

#import "@local/quillmark-helper:0.2.0" as qm
#import "@local/billing-kit:0.1.0" as kit
#import "@local/cards-kit:0.1.0": qr-modules

// 4.2.2: the most characters each part of an address holds.
#let _room = (name: 70, street: 70, building_number: 16, postal_code: 16, town: 35)
#let _message-room = 140
#let _least = 0.01
#let _most = 999999999.99
// 6.2: a code has at most this many modules on a side.
#let _modules = 117

// 4.1.1: the characters a code may hold.
#let _foreign = regex("[^\u{20}-\u{7E}\u{A0}-\u{17F}\u{218}-\u{21B}\u{20AC}]")

// The marks a word processor types where the character set has only the keyboard's.
#let _plain = (
  "‘": "'", "’": "'", "‚": "'", "“": "\"", "”": "\"", "„": "\"", "‹": "'", "›": "'",
  "‐": "-", "‑": "-", "–": "-", "—": "-", "−": "-", "…": "...",
)

/// A field as the code holds it: one line, in the characters the code has. The payment part prints
/// the same string.
#let plain(value) = {
  let text = qm.str(value)
  if text == none or text == "" { return "" }
  for (typed, kept) in _plain { text = text.replace(typed, kept) }
  text.replace(regex("\s+"), " ").trim()
}

#let _country(record) = upper(plain(record.country))

/// A `from` or `bill_to` record as the seven lines of an address, named as its fields are.
#let party(record, name: none) = (
  name: if name != none { name } else { plain(record.name) },
  street: plain(record.street),
  building_number: plain(record.building_number),
  postal_code: plain(record.postal_code),
  town: plain(record.town),
  country: _country(record),
)

#let _foreign-character(text) = {
  let found = text.find(_foreign)
  if found != none { "The Swiss QR Code cannot hold the character " + found + ". Write it another way." }
}

/// What is wrong with an address from `party`: a dictionary of messages under its field names.
#let party-faults(party) = {
  let faults = (:)
  let missing = (
    name: "The payment part needs a name here.",
    postal_code: "The payment part needs the postal code.",
    town: "The payment part needs the town.",
  )
  for (key, room) in _room {
    let text = party.at(key)
    let fault = if text == "" { missing.at(key, default: none) } else if text.clusters().len() > room {
      "The payment part holds " + str(room) + " characters here. Shorten it."
    } else { _foreign-character(text) }
    if fault != none { faults.insert(key, fault) }
  }
  if party.country.find(regex("^[A-Z]{2}$")) == none {
    faults.insert("country", "Type the country's two-letter code, such as CH, LI or DE.")
  }
  faults
}

// 2.8: the bank numbers that make an IBAN a QR-IBAN.
#let _is-qr-iban(account) = {
  let bank = account.text.slice(4, 9)
  bank.find(regex("^[0-9]{5}$")) != none and int(bank) >= 30000 and int(bank) <= 31999
}

/// What is wrong with an account read by `kit.iban`.
#let account-fault(account, currency) = {
  let home = account.country in ("CH", "LI")
  if not account.valid or (home and account.text.len() != 21) {
    "This IBAN is mistyped: its check digits or its length do not match. Copy it again from your bank."
  } else if not home {
    "A QR-bill pays only into an account whose IBAN begins with CH or LI, so the page prints no payment part."
  } else if currency == "EUR" and _is-qr-iban(account) {
    "This is a QR-IBAN, which takes payments in CHF only. Type the account's ordinary IBAN for an invoice in EUR."
  }
}

// Annex B: the check digit of a QR reference, by modulo 10 recursive.
#let _table = (0, 9, 4, 6, 8, 2, 7, 1, 3, 5)
#let qr-check-digit(digits) = str(calc.rem(10 - digits.clusters().fold(0, (carry, it) => _table.at(calc.rem(carry + int(it), 10))), 10))

/// A payment reference without its spaces.
#let reference-text(value) = upper(plain(value).replace(" ", ""))

/// What is wrong with a reference from `reference-text`, for a sound account.
#let reference-fault(reference, account) = {
  let digits = reference.find(regex("^[0-9]+$")) != none
  if _is-qr-iban(account) {
    if reference == "" {
      "This account's QR-IBAN needs a QR reference of 27 digits. Without a reference, type the account's ordinary IBAN."
    } else if digits and reference.len() == 26 {
      "A QR reference has 27 digits. The last one is a check digit, which for these 26 is " + qr-check-digit(reference) + "."
    } else if not digits or reference.len() != 27 {
      "A QR-IBAN takes a QR reference, which has 27 digits."
    } else if reference.find(regex("[1-9]")) == none {
      "A QR reference cannot be all zeros."
    } else if reference.last() != qr-check-digit(reference.slice(0, 26)) {
      "This QR reference is mistyped: its last digit, the check digit, does not match the others."
    }
  } else if digits and reference.len() in (26, 27) {
    "This looks like a QR reference, which goes only with a QR-IBAN. Type that IBAN, or a creditor reference that begins with RF."
  } else if reference != "" {
    if reference.find(regex("^RF[0-9]{2}[0-9A-Z]{1,21}$")) == none {
      "An ordinary IBAN takes a creditor reference: RF, two check digits, and up to 21 letters and digits. Any other text goes in the message."
    } else if kit.mod-97(reference.slice(4) + reference.slice(0, 4)) != 1 {
      "This creditor reference is mistyped: its two check digits after RF do not match the rest."
    }
  }
}

/// What is wrong with a message to the payee.
#let message-fault(message) = {
  if message.clusters().len() > _message-room { "The message holds 140 characters. Shorten it." } else { _foreign-character(message) }
}

/// Whether a payment part can ask for `amount`.
#let payable(amount) = amount >= _least and amount <= _most

/// An amount as the code holds it. The payment part prints it with a space between thousands.
#let _figure(amount) = kit.money(amount, symbol: false, style: (group: ""))

/// 4.2.2: the code's 31 lines. `debtor` and `amount` may be `none`, for the payer to fill in.
#let payload(account, creditor, amount, currency, debtor, reference, message) = {
  let address(party) = if party == none { ("",) * 7 } else {
    ("S", party.name, party.street, party.building_number, party.postal_code, party.town, party.country)
  }
  (
    "SPC", "0200", "1",
    account.text,
    ..address(creditor),
    ..address(none),
    if amount == none { "" } else { _figure(amount) }, currency,
    ..address(debtor),
    if reference == "" { "NON" } else if reference.starts-with("RF") { "SCOR" } else { "QRR" }, reference,
    message,
    "EPD",
  ).join("\n")
}

/// Whether the payload fits the largest code the guidelines allow.
#let fits(payload) = {
  let across = qr-modules(payload)
  across != none and across - 8 <= _modules
}
