# Statement of account

## The document's job

A statement lists everything that moved a client's account over a period and says what is owed now. The seller's accounts desk writes it, monthly or quarterly; the client's checks it against their own books and pays from it. They look for the balance, how much of it is late, and any line they do not recognize.

## Convention

The page is a ledger: an opening balance, dated entries with charges and credits in their own columns, a running balance, a closing balance, and what is owed sorted by age (not yet due, 1 to 30 days late, 31 to 60, 61 to 90, over 90).

## Fields

Shared with the invoice, key for key: `number`, `issued` (titled "Statement date" in the form and "Issued" on the page, as on its siblings), `terms`, `currency`, `payment_details`, `paper`, `bill_to` (titled "Account of"), `from`.

| Field | Type | Why |
| --- | --- | --- |
| `period_start`, `period_end` | dates | What the statement covers. An entry dated outside warns at its row. |
| `opening_balance` | number, may be negative | The last statement's closing balance. |
| `opening_invoices` | rows of `date`, `amount`, optional | How old the opening balance is, which the balance alone cannot say. Needed only while some of it is unpaid. |
| `entries` | rows of `date`, `kind`, `number`, `detail`, `amount` | One list, as a bank statement is, and not a list each of invoices and payments, so it can be pasted from a ledger. `kind` gives the sign, so every `amount` is typed positive, as the kit's documents print it: a credit note's total goes in as it stands. Capped at 120. |
| `terms` | enum, default `net_30` | The account's terms, from which lateness is counted. One for the account; a client with several terms is aged by the usual one. |

Left out on purpose: balances and totals (computed); a due date for each invoice (it would be blank on every payment and double the typing for the few clients whose terms vary); matching each payment to an invoice (below); a remittance slip (the client pays by transfer and quotes the statement's number).

## What the plate computes

- The order. Entries print by date whatever order they were typed in; same-day entries keep the writer's order, and undated ones go last.
- The running balance after each entry, and the four figures of the summary.
- How late the balance is. Payments and credits clear the oldest amount first, which is how a running account is ordinarily settled, and the page says so beside the figures. Each amount left is due its date plus the terms, and is late by the days from then to the statement date. The opening balance is aged by its `opening_invoices`. Whatever part of it they do not explain has no known age, so while unpaid it prints in a column of its own, "Brought forward", and is never called late or not yet due; the line under the balance then says "or more is past due". Where the opening invoices come to more than the opening balance, the difference was credit already on the account, and it clears the oldest amounts like any other, so the ages always add up to the balance; the field warns, since it may also be a forgotten opening balance. An undated entry prints under "No date" and warns. So do an entry dated after the statement and an opening invoice dated within the period.

A balance below zero prints as "Credit balance", unsigned. The ages print only while something is owed. `terms: other` with no days leaves no ages, and warns. Dates carry their year only where the entries cross one.

## Design

**A ledger, then an answer.** The three money columns stand on the kit's `aside`, so the summary sits under them, and so do the last three ages, also where a large sum widens the columns. Credits are the one column in the accent, the kit's color for money coming in, and a scan down the page tells invoices from payments. The large figure is the balance, with what is past due in small type under it, and the ages close the page between two hairlines, empty ones muted. Where an amount is too wide for that, the ages stand in equal columns over two lines, or as many as they need.

The word at the head is "Statement"; the full name is the PDF's title.

The blank is a **document**: the word, today's date and the default terms.

## Fonts and scripts

The kit's Figtree and Instrument Serif cover the Latin of western, central and northern Europe; "Łukasz Żółć & Ærøskøbing Straße" sets whole. Tested in a name and an address: Greek prints in part: the engine falls back to Noto Sans Math, so it looks foreign beside Figtree and takes no semibold, and a word that begins with an accented letter (Άννα, Έλλη) draws empty boxes. Cyrillic and Japanese draw empty boxes throughout. The render warns of every empty box with `typst::missing_glyph`. English only for now, as for every quill but the calendar.

## What Word cannot hold

- `docx::spacing_dropped`: the foot is pushed to the bottom of the page with `v(1fr)`; in Word it follows the closing, and its rule sits close under the line above.
- `docx::font_weight_flattened`: medium weight becomes regular.
- Rows. The PDF never splits a row; through LibreOffice a long document can split one between its first line and its detail.

Everything else, the band, the table with its repeating header, the totals and the page count, is Word's own. Looked at through LibreOffice, not Word itself.

## Fields no click reaches

In the example, `paper` (it sets the page).

## Showcase

`showcase.md` is the example with its organisation's logo, which an example document cannot hold.

## Fixtures

`minimal` (one entry, no period); `maximal` (49 entries over a year, four pages); `a4` (GBP, all late); `credit` (opens and closes in credit, EUR); `late` (every age, entries typed out of order, an opening balance of unknown age); `carried` (the month after `late`, its opening balance aged by its invoices); `held` (opening invoices that come to more than the opening balance, which warns on purpose); `large` (six ages of seven figures in SEK, on two lines); `unbroken` (long tokens, an undated entry and terms with no days, which both warn on purpose).
