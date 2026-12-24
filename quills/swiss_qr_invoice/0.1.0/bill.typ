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

// ISO 3166-1's two-letter codes, and the ones people type for a country whose code is another.
#let _countries = (
  "AD AE AF AG AI AL AM AO AQ AR AS AT AU AW AX AZ BA BB BD BE BF BG BH BI BJ BL BM BN BO BQ BR",
  "BS BT BV BW BY BZ CA CC CD CF CG CH CI CK CL CM CN CO CR CU CV CW CX CY CZ DE DJ DK DM DO DZ",
  "EC EE EG EH ER ES ET FI FJ FK FM FO FR GA GB GD GE GF GG GH GI GL GM GN GP GQ GR GS GT GU GW",
  "GY HK HM HN HR HT HU ID IE IL IM IN IO IQ IR IS IT JE JM JO JP KE KG KH KI KM KN KP KR KW KY",
  "KZ LA LB LC LI LK LR LS LT LU LV LY MA MC MD ME MF MG MH MK ML MM MN MO MP MQ MR MS MT MU MV",
  "MW MX MY MZ NA NC NE NF NG NI NL NO NP NR NU NZ OM PA PE PF PG PH PK PL PM PN PR PS PT PW PY",
  "QA RE RO RS RU RW SA SB SC SD SE SG SH SI SJ SK SL SM SN SO SR SS ST SV SX SY SZ TC TD TF TG",
  "TH TJ TK TL TM TN TO TR TT TV TW TZ UA UG UM US UY UZ VA VC VE VG VI VN VU WF WS YE YT ZA ZM",
  "ZW",
).join(" ").split(" ")
#let _mistaken = (UK: "GB", EL: "GR", FL: "LI")

// The letters people set before a postal code, where they are not the country's own code.
#let _before-code = (D: "DE", A: "AT", F: "FR", I: "IT", L: "LU", B: "BE", FL: "LI")

// How many digits a postal code has, where it is digits alone: at home, next door, and in the
// countries whose codes can begin with 0, which a document file drops from a code without quotes.
#let _digits = (CH: 4, LI: 4, NO: 4, DE: 5, EE: 5, ES: 5, FI: 5, FR: 5, IT: 5, MC: 5)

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
  // An accent typed or pasted as a character of its own joins its letter.
  // Marks nobody sees, such as a zero-width space, come with a paste too.
  text = text.normalize(form: "nfc").replace(regex("[\u{AD}\u{200B}-\u{200F}\u{2060}\u{FEFF}]"), "")
  for (typed, kept) in _plain { text = text.replace(typed, kept) }
  text.replace(regex("\s+"), " ").trim()
}

// 4.2.2: a postal code goes without the country, which many people write before it, as in CH-1003.
#let _postal-code(value, country) = {
  let code = plain(value)
  let typed = code.match(regex("^([A-Za-z]{1,3})[ -]+([0-9].*)$"))
  if typed == none { return code }
  let (letters, rest) = typed.captures
  if country in (upper(letters), _before-code.at(upper(letters), default: none)) { rest } else { code }
}

#let _country(record) = upper(plain(record.country))

/// A `from` or `bill_to` record as the seven lines of an address, named as its fields are.
#let party(record, name: none) = (
  name: if name != none { name } else { plain(record.name) },
  street: plain(record.street),
  building_number: plain(record.building_number),
  postal_code: _postal-code(record.postal_code, _country(record)),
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
  if "postal_code" not in faults {
    if party.postal_code.find(regex("^[A-Za-z]{1,3}-[0-9]")) != none {
      faults.insert("postal_code", "Type the postal code alone, and the country in its own field.")
    } else if party.country in _digits and party.postal_code.find(regex("^[0-9]{" + str(_digits.at(party.country)) + "}$")) == none {
      faults.insert("postal_code", "A postal code in " + party.country + " has " + str(_digits.at(party.country)) + " digits. Check it and the country's code." + if party.country not in ("CH", "LI") { " In a document file, put a code that begins with 0 in quotes." })
    }
  }
  if party.country in _mistaken {
    faults.insert("country", "Type " + _mistaken.at(party.country) + ", which is this country's ISO code.")
  } else if party.country not in _countries {
    faults.insert("country", "Type the country's two-letter ISO code, such as CH, LI or DE.")
  }
  faults
}

/// Whether an address has its house number in the street, which 4.3.1 advises against. A post
/// office box ends in a number too.
#let house-number-in-street(party) = {
  party.building_number == "" and party.street.find(regex("[ .][0-9]+ ?[A-Za-z]?$")) != none and party.street.find(regex("(?i)postfach|case postale|casella postale|box|^cp ")) == none
}

/// The account a writer typed, for `kit.iban`: hyphens and points between its groups fall away.
#let account-text(value) = plain(value).replace(regex("[-.]"), "")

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
