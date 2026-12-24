# Direct deposit form

## The document's job

The form an employer hands a new hire, or anyone changing banks, so pay goes straight into their accounts. Payroll types its part once and prints a stack; the employee types theirs and prints one to sign, or fills the blank by hand. The clerk who keys the numbers in, checking them against the voided check, fears a mistyped digit and an unclear split, so each digit gets its own box and each account one choice of how much.

## Convention

No standard prescribes the form. Nacha calls a written authorization best practice; Regulation E bars requiring a particular bank (12 CFR 1005.10(e)); California requires consent (Labor Code 213(d)). Real forms (Utah's FI 21, Vanderbilt's, Intuit's, Rippling's) carry the parts below.

An ABA routing number has nine digits and passes a check: 3(d1 + d4 + d7) + 7(d2 + d5 + d8) + (d3 + d6 + d9) is a multiple of 10. The ACH account field holds 17 characters. So the form is US-only, in US dollars, with no `currency`.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `action` | enum `start`, `change`, `stop`, no default | `change` replaces every earlier instruction. Titled "What you want to do", as the page asks. |
| `accounts` | rows, max 3 | What one page holds beside everything else; almost every split. A row nobody has typed in (no bank, numbers or type, `rest` and 0) prints as an empty panel to fill by pen, takes no part in the checks and warns once. |
| `accounts.bank_name` | text, max 32 | 32 characters fill the 75 mm space at 12 pt Bold; in capitals, as statements often print them (`WREN MOOR WOMEN'S MUTUAL MEMBERS`), the cap wraps to two lines at 10 pt (see the type rule below). Latin letters, as on the statement. |
| `accounts.routing` | text, max 11 | Nine digits, separators (space, hyphen, dot) ignored. Text, for leading zeros. |
| `accounts.account_number` | text, max 24 | Up to 17 letters and digits once spaces and hyphens are removed. |
| `accounts.account_type` | enum `checking`, `savings` | |
| `accounts.deposit` | enum `rest`, `amount`, `percent`, default `rest` | One choice per account. |
| `accounts.figure` | number, min 0, max 9999.99, default 0 | The dollars or the percentage, as `deposit` says; an amount past the cent or a percentage past two places warns, since the page prints it rounded. The brief first gave each choice its own variant field; the engine allows `variants` on a card's field or an object's property but not inside an array row (`quill::variant_placement`), so one figure serves both, and the plate reads it only for `amount` or `percent`. One field still means no account holds both an amount and a percentage. |
| `verification` | enum `voided_check`, `bank_letter`, no default | Titled "Proof of the numbers", as the page heads it. |
| `paper` | enum `us_letter`, `a4`, default `us_letter` | Last among the ungrouped fields. |
| `employee` | object: `name` (max 34), `employee_id` (max 12), `department` (max 20) | The shared person shape, cut to what matches a record. No SSN, address, phone or email: payroll holds them, and a form with bank numbers should carry nothing more. `name` is 34, not 38, because 34 characters fill the 75 mm space; 34 capitals (`MAXIMILIAN WOJCIECHOWSKI-MALMSTROM`) wrap to two lines at 10 pt there and beside the signature. Every cap here was measured in capitals: `WAREHOUSE & DISPATCH` wraps in the department, a single word such as `TELECOMMUNICATIONS` prints a little under 10 pt, and `WWM-2026-418` fits the employee ID at 12 pt; its help asks for Latin letters, as payroll's records and the bank hold the name. |
| `employer` | object: `name` (max 44), `logo` (image), `address` (lines, max 46), `email` (max 30), `phone` (max 14), `form_number` (text, max 32), `instructions` (richtext line, max 110) | `email` before `phone`, as the shared shape orders them; the header prints phone first, the shorter. `form_number` names the employer's form ("PR-02 (rev. 2026-01)"), not this copy: not the shared `number`. `instructions`: where to return it, when changes take effect, and, where state law requires, that direct deposit is voluntary. |

No body, date or signature field: they are written when signed, by hand. The quill never signs.

## What the plate computes and checks

It prints the employee's name in section 1 and again on the "Print name" line, numbers one character to a comb cell, choices as ticked boxes, dollar amounts with grouping and two places (`1,250.00`, through the money kit), and `employer.address` on one line, comma-joined. The authorization is set as two table cells of even length: the plate measures the wording and moves the break so the columns differ by at most a line, whatever the employer's name. A typed `stop` form leaves out the key, the accounts and the proof, numbers the authorization 3 and prints the stop wording. Where `action` is blank (the paper blank, or a typed form left to tick by hand), section 3 says on its heading line "If you tick Stop, skip to section 5", and section 5 carries both statements, each headed by its choice ("If you tick Start or Change:", "If you tick Stop:") and flowed together through the two columns, so whoever ticks Stop by pen never signs a request for deposits. Typed values print on one line at 12 pt Bold and shrink to fit their space, but no smaller than 10 pt, the size of the label above them (the owner's rule for long names). Past that they wrap to two lines at 10 pt Bold, which an 8 mm box and the signature row's 10 mm both hold; only a word wider than the whole space sets the two lines smaller, down to 9 pt. A value two lines cannot hold is cut at the box and warns. Nothing is clipped otherwise, so no letter's edge is lost, and the warning comes only from a value that truly does not fit, never from a rounding error at the box's edge. Header lines print on one line at 10 pt and shrink to 9 pt, and no line prints larger than the employer's name above it: a long name shrinks the block together rather than wrapping, since a second line would push the fullest pages (the employer's blank with a logo, `maximal` left blank) onto a second page. A header line wider than the column at 9 pt wraps inside it, clipped to it, and warns.

It warns at the field when:

- a routing number holds anything but digits ("A routing number holds only digits. Check for a letter O, l or I typed in place of 0 or 1."), is not nine digits, starts outside 00–12, 21–32 or 61–72 (80, traveler's checks, takes no deposit), or fails the check digit ("This routing number fails its check digit. Copy it again from the bottom of a check, or ask your bank.");
- an account number is over 17 characters, or holds anything but letters, digits, spaces and hyphens;
- a row with a number typed has no account type;
- the split cannot be paid as written: two accounts take the rest; none does and the percentages miss 100 (where none takes a percentage, "No account takes the rest of your pay. Choose “The rest” for one account."); the percentages pass 100; or they make 100 beside a rest, which gets nothing, or beside a fixed amount, warned at the figure ("The percentages already make 100% of net pay, so this amount cannot be paid. Lower a percentage or make one account take the rest.");
- an amount or a percentage is 0 ("A deposit of 0 sends nothing. Remove the account or enter a figure."), the account taking the rest carries a figure, an amount goes past the cent ("An amount is in dollars and cents, so this prints as 150.56. Round it to the cent.") or a percentage past two places;
- an account row is empty ("This account is empty, so it prints as boxes to fill in by hand. Remove it if you meant no account here."), or is typed but has neither number ("This account has no routing or account number. Type them, or write them in by hand before signing."), at its routing number;
- the employee's name or a bank name holds letters of another script ("The form prints Latin letters only. Write this as payroll’s records and your bank have it.");
- two rows hold the same routing and account number;
- accounts are listed and `action` is blank or `stop`, or `action` is `start` or `change` and `verification` is blank;
- a typed value needs more than two lines in its box, a header line is wider than its 90 mm column even at 9 pt, the instructions pass two lines, or the page runs past one.

The checks are aids, and one error they cannot see: a check number run on to the account number within 17 characters (`000005550142` and `1042` make 16) passes every rule, since account numbers vary in length. The key's "Check number: do not copy" and the field's help are the defence; past 17 characters the length warning names the likely cause.

The checks are aids. The page says amounts and percentages are of net pay, paid in the order listed, the rest last; "Proof of the numbers" says what payroll checks against.

The check-digit rule was run, through the plate itself, against twelve published routing numbers of large US banks and the Federal Reserve and against 23 corrupted copies of them (one digit changed, or the first two swapped): every valid number passed and every corrupted one warned. The script and the numbers stay in the builder's scratch space; no real routing number is in this repository.

## Authorization wording

Original to the gallery, and fixed: the owner's call, with an override possible later as a PATCH. For `start`, `change` and the blank:

> I authorize {employer} ("my employer") to deposit my net pay into the account or accounts on this form, in the amounts I have set out. If a deposit is made in error, I authorize my employer to correct it by a reversing entry for no more than the amount deposited in error, and I authorize my bank to accept these entries. This replaces any earlier direct deposit instructions I have given and stays in effect until my employer receives a new form or written notice from me and has had reasonable time to act on it. I may choose any bank or credit union.

With no employer name, the opening reads "I authorize my employer to deposit". For `stop`, and on the blank under its own heading:

> Please stop depositing my pay. I understand I will be paid by another method my employer offers, once payroll has had reasonable time to act on this form.

On a form whose choice is left blank, the two statements are headed "If you tick Start or Change:" and "If you tick Stop:" in SemiBold; the wording itself is unchanged. The description calls it sample wording to check against state rules, not legal advice. No fillable PDF fields, also the owner's call: Typst text boxes have no comb flag, and form fields cost the accessible PDF.

## Design

The convention is the government-style office form: numbered sections, labels over write-on boxes, a shaded office box. The idea is the **digit comb**: one character to a 5 × 8 mm cell, so typed and hand-filled numbers read alike, with a drawn key that shows where each number sits on a check.

- **Typeface.** Atkinson Hyperlegible Next (Braille Institute, SIL OFL), static TTF from googlefonts/atkinson-hyperlegible-next at the commit google/fonts ships: Regular, SemiBold, Bold. It tells 0 from O (its zero is slashed by default), 1 from l and I, 5 from S and 8 from B, the whole problem of copying bank numbers.
- **Type scale.** 18 pt Bold level-1 heading, "Direct deposit form". 12 pt Bold section heads (level 2), panel letters and typed values (down to 10 pt, then two lines at 10 pt). 10 pt SemiBold labels and the two run-in conditions of the blank's authorization; 10 pt Regular notes, header lines (down to 9 pt where long, never larger than the employer's name), tick-box words and the authorization, set in two 86 mm columns of about 50 characters a line, and `instructions` in 110 mm, as ABS keeps lines to 110–115 mm. 9 pt for the form number, the key's labels and the payroll box; 9 pt tracked capitals for the payroll heading and the security line.
- **Frame.** One 184 mm frame centred on both papers (side margins 16 mm on Letter, 13 mm on A4), 10 mm top and bottom. A 6 mm hanging column holds the section numbers 1 to 5 (ink blue) and the panel letters A to C (black), so "section 1" and "account A" never share a name, even on a photocopy; every label, box and line of text starts on its edge. Edges recur down the page: 55 mm (the account comb, the answers of sections 2 and 4, the skip note), 98 mm (the second choice of sections 2 and 4, on a 43 mm pitch from 55), 75 mm (the bank name, the full name), 85 mm (deposit, employee ID), 140 mm (the account comb's end, the date) and 150 mm (the account type).
- **Measures.** Write-on boxes 8 mm tall (10 mm for the signature row, 8 mm in the payroll band) in 0.5 pt rules, and tick boxes 4 mm in 0.75 pt, as ABS gives; combs 0.75 pt outside and 0.5 pt between cells, routing 45 mm and account 85 mm, filled from the left as handwriting is.
- **Header.** Left: an optional logo, 12 mm tall and at most 20 mm wide, then the title over the form number. Right, 90 mm, ranged right: employer name (SemiBold), the joined address, phone · email. Each line keeps to one line, down to 9 pt ("NORTHEASTERN REGIONAL MEDICAL ASSOCIATES LLC", 44 capitals, fits at 9 pt), and the address and contact line never print larger than the name, so a long name shrinks the block together; a line wider still wraps inside the column and warns. The instructions follow under the title.
- **Sections.** 1 About you: full name (75 mm), employee ID (40), department (43). 2 What you want to do and 4 Proof of the numbers answer on their heading's line, their tick boxes on a 43 mm pitch from the account comb's edge, so the second choices of both line up; it keeps the short questions to one line each. 3 Your accounts: a one-line note, the key, then up to three panels, 4 mm apart (twice the gap inside a panel). 5 Your authorization, then Signature (55 mm), Print name (65) and Date (38, room for a handwritten "12/23/2026"). A 34-character name of average width fits Print name's 65 mm on one line at 10 pt or more; a wide one, or one in capitals, wraps to two lines at 10 pt in its 10 mm box, never smaller than the label above it and never cut.
- **Account panel,** about 27 mm, two rows after the letter column. Row one: bank name (75 mm), then the deposit choice (93), labelled "Deposit (tick one)": "The rest", "$" with a 30 mm box, an 18 mm box with "%" after it; a handwritten "1,250.00" and "33.5" fit. Row two: routing comb, account comb, and Checking over Savings, each centred on its row.
- **The key.** "On a check:" ends the note, and under it an original drawing of a personal check's bottom edge: an open frame with rounded corners, zeros for digits on the combs' 5 mm pitch and directly above them, the transit and on-us symbols drawn as small bars (the face lacks U+2446–2449), and bracketed "Routing number (9 digits)", "Account number" and "Check number: do not copy". The check number sits over the account type column, clear of the account comb: a check number run onto the account number is clerks' commonest error.
- **Palette.** Black text and rules, one ink blue (`#1F3A5F`) for section numbers and the payroll heading, its 10% tint for the payroll box. Nothing depends on colour; the blank photocopies cleanly.
- **Foot.** The payroll box sits at the foot of the page (received, entered by, prenote sent, effective date, labels inside the boxes, always blank); the security line prints in the bottom margin: "This form holds bank account numbers. Keep it in a locked file, and never send it by email."

The tightest page is the employer's blank on Letter (`logo`): a logo and two lines of instructions over the blank's both statements. It keeps about 1.3 mm above the payroll box, with a 44-character employer name as well, in capitals too, since the name only reflows the columns and the header keeps its three lines. `maximal` (a logo, two lines of instructions, three accounts, a 44-character employer) keeps about 11 mm, and `maximal` with `action` left blank still fits. The plain blank keeps about 19 mm, the white above the payroll band. A4 keeps 17 mm more.

## The blank

A **paper form**: every label over its box or comb, every choice an empty box, three empty panels, the skip note for a stop, both statements headed by their choice, with "my employer", the signature row and the payroll box. Looked at full size as a form to fill by pen: each comb cell takes one handwritten digit, the dollar box a figure to the cent, and nothing asks to be written where there is no room. A typed form prints the same frame with only its typed panels, or three empty ones when none is typed, so an employer can print its own header on a stack of blanks.

## Paper sizes

US Letter and A4, portrait, one page, measured in millimetres to fit both; A4 serves US employers' offices abroad.

## Fonts and scripts

Latin, including Central European names (`Zoë Łukasiewicz-Østergaard` prints in the face). Tested in other scripts:

- Greek (`Ζωή Παπαδοπούλου`) prints in the engine's built-in fallback face, at a lighter weight, with no engine warning.
- Cyrillic (`Ольга Кузнецова`) and Japanese (`山田 太郎`) print as empty boxes, with `typst::missing_glyph`.

So the form takes Latin letters, as a US payroll record and the ACH entry hold the name: the help of `employee.name` and `bank_name` says so, and a letter of another script in either warns at the field. Other fields (department, employee ID) get the engine's behaviour above.

## What Word cannot hold

- `docx::spacing_dropped`: the payroll box is pushed to the foot with `v(1fr)`; in Word it follows the signature row. Word also drops a fixed space after the signature row, so the row's grid ends in an empty 3 mm row that keeps the band clear of it.
- `docx::font_weight_flattened`: SemiBold labels become Word's bold.

The combs, tick boxes, panels and the authorization are Word tables, so they stay side by side; ticks and the key's brackets are drawn lines, not pictures; the key's digits and symbols are placed shapes, which LibreOffice draws in place. The dollar and percent boxes are the borders of their own table cells: drawn as boxes inside the cells, Word set them about 2 mm low, and the percent box's lower edge struck through "Checking" in every panel. In LibreOffice's rendering of the example and the blank, nothing now overlaps; the key's open frame closes into a plain rectangle. Word proper has not been tried.

## Fields no click reaches

`paper` sets the page and prints nothing. Every other filled field of the example is reached: computed text (the joined address, the amount, the combs, the ticked boxes) is claimed with `qm.region`, and the "%" sign opens `figure` where the boxes are empty (their lines belong to the table cell, which no region can claim).

## The tagged PDF

The outline reads "1 About you" through "5 Your authorization" (the number and title separated by a space inside the number's box). A ticked box carries a tagged, unprinted figure with the alternative text "Ticked", so a reader hears which choice is made; an empty box is a drawing with no text. The key's drawing, its zeros and symbols, is an artifact, so a reader hears "On a check:" and then the three bracket labels.

## Fixtures

`minimal` (one account), `maximal` (a logo, every bound at its cap, three accounts: an amount, a percentage, the rest), `a4` (the maximal on A4), `stop` (the stop form), `split` (three percentages making 100, no rest), `logo` (the employer's blank: header, logo and instructions, no employee), `mistakes` (a failed check digit, a bad prefix, a six-digit check number run on to the account past 17 characters, no type, a zero figure, a duplicate, percentages over 100 and no proof chosen: it renders with ten warnings), `typos` (a letter O in a routing number, a full stop pasted after an account number, an amount past the cent, and an empty third row: four warnings), `capitals` (every name in capitals at its cap, as statements and records print them: the full name, the bank, the department and the Print name wrap to two lines at 10 pt, the 43-character employer shrinks the header together; no warnings). `npm run check` prints both sets as notes.

No real bank details: every routing number is `000000000` (prefix 00, check sum 0), account numbers are plainly fake (`000005550142`), and `mistakes` uses `000000001` for the check digit. The example: Tern & Thimble Studio, an invented upholstery workshop, form PR-02. A new hire, Jordan Ellery, starts direct deposit: $150 to savings at the invented Kestrel Lake Credit Union, the rest to checking at the invented Thistledown Savings Bank, a voided check attached. The fixture logo is a T&T ring drawn for the gallery.

## Check notes

`npm run check -- direct_deposit_form` prints the ten `mistakes` warnings, the four `typos` warnings, the two Word notes above and the `paper` regions note, and nothing else.

## Sources

- https://www.nacha.org/news/importance-compliant-ach-authorizations
- https://en.wikipedia.org/wiki/Bank_number
- https://developer.tazapay.com/API-Reference/appendix/ABA-Routing-Number-Validation
- https://www.thomsonreuters.com/en-us/help/accounting-cs/direct-deposit/ach-structure-and-contents/ach-structure-and-content-1.html
- https://california.public.law/codes/ca_lab_code_section_213
- https://finance.utah.gov/wp-content/uploads/FI021-1.pdf
- https://hr.vanderbilt.edu/forms/Direct-Deposit-Form-5.11.18.pdf
- https://static.onlinepayroll.intuit.com/flhelp/595/P007_FSP/Content/Resources/PDFs/Authorization_for_Direct_Deposit_IFSP.pdf
- https://www.rippling.com/blog/direct-deposit-authorization-form
- https://abs.gov.au/statistics/standards/abs-forms-design-standards/2023/paper-forms-design-standards-lines-and-boxes
- https://www.abs.gov.au/statistics/standards/abs-forms-design-standards/2023/paper-forms-design-standards-typography
- https://ftp-master.debian.org/new/fonts-atkinson-hyperlegible-next_0.0~git20250221.7925f50-2.html
- https://fontsource.org/fonts/atkinson-hyperlegible-next/about
