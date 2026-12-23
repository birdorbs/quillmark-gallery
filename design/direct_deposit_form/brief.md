# Direct deposit form

## The document's job

The form an employer hands a new hire, or anyone changing banks, so pay goes straight into their accounts. Payroll types its part once and prints a stack; the employee types theirs and prints one to sign, or fills the blank by hand. The clerk who keys the numbers in, checking them against the voided check, fears a mistyped digit and an unclear split, so each digit gets its own box and each account one choice of how much.

## Convention

No standard prescribes the form. Nacha calls a written authorization best practice; Regulation E bars requiring a particular bank (12 CFR 1005.10(e)); California requires consent (Labor Code 213(d)). Real forms (Utah's FI 21, Vanderbilt's, Intuit's, Rippling's) carry the parts below.

An ABA routing number has nine digits and passes a check: 3(d1 + d4 + d7) + 7(d2 + d5 + d8) + (d3 + d6 + d9) is a multiple of 10. The ACH account field holds 17 characters. So the form is US-only, in US dollars, with no `currency`.

## Fields

| Field | Type | Why |
| --- | --- | --- |
| `action` | enum `start`, `change`, `stop`, no default | `change` replaces every earlier instruction. |
| `accounts` | rows, max 3 | What the height budget holds; almost every split. |
| `accounts.bank_name` | text, max 32 | Fills its 72 mm space at 12 pt; wider text warns. |
| `accounts.routing` | text, max 11 | Nine digits, separators ignored. Text, for leading zeros. |
| `accounts.account_number` | text, max 24 | Up to 17 letters and digits once separators are removed. |
| `accounts.account_type` | enum `checking`, `savings` | |
| `accounts.deposit` | enum `rest`, `amount`, `percent`, default `rest`; `amount` carries `amount` (number, min 0, max 9999.99), `percent` carries `percent` (number, 0–100) | One choice with its figure as a variant field, so no account holds both. |
| `verification` | enum `voided_check`, `bank_letter`, no default | |
| `paper` | enum `us_letter`, `a4`, default `us_letter` | Last among the ungrouped fields. |
| `employee` | object: `name` (max 38), `employee_id` (max 12), `department` (max 20) | The shared person shape, cut to what matches a record. No SSN, address, phone or email: payroll holds them, and a form with bank numbers should carry nothing more. |
| `employer` | object: `name` (max 44), `logo` (image), `address` (lines, max 46), `phone` (max 14), `email` (max 30), `form_number` (text, max 32), `instructions` (richtext line, max 110) | `form_number` names the employer's form ("PR-02 (rev. 2026-01)"), not this copy: not the shared `number`. `instructions`: where to return it, when changes take effect, and, where state law requires, that direct deposit is voluntary. |

No body, date or signature field: they are written when signed.

## What the plate computes and checks

It prints the employee's name on the "Print name" line, numbers in the combs, choices as ticked boxes, and `employer.address` on one line, comma-joined. A typed `stop` form leaves out the key, panels and verification. It warns at the field when:

- a routing number is not nine digits, starts outside 00–12, 21–32 or 61–72 (80, traveler's checks, takes no deposit), or fails the check digit ("This routing number fails its check digit. Copy it again from the bottom of a check, or ask your bank.");
- an account number is over 17 characters, or holds anything but letters, digits and separators;
- the split cannot be paid as written: two accounts take the rest; none does and the percentages miss 100 (where none takes a percentage, "No account takes the rest of your pay. Choose 'The rest' for one account."); the percentages pass 100; or they make 100 beside a rest, which gets nothing, or beside a fixed amount, warned at the amount ("The percentages already make 100% of net pay, so this amount cannot be paid. Lower a percentage or make one account take the rest.");
- an amount or a percentage is 0 ("A deposit of 0 sends nothing. Remove the account or enter a figure.");
- two rows hold the same routing and account number;
- accounts are listed and `action` is blank or `stop`, or `action` is `start` or `change` and `verification` is blank;
- a header line is wider than its column, or the page runs past one.

The checks are aids. The form says payroll verifies against the attachment, and that figures are of net pay, paid in the order listed, the rest last.

## Authorization wording

Original to the gallery. For `start`, `change` and the blank:

> I authorize {employer} ("my employer") to deposit my net pay into the account or accounts on this form, in the amounts I have set out. If a deposit is made in error, I authorize my employer to correct it by a reversing entry for no more than the amount deposited in error, and I authorize my bank to accept these entries. This replaces any earlier direct deposit instructions I have given and stays in effect until my employer receives a new form or written notice from me and has had reasonable time to act on it. I may choose any bank or credit union.

With no employer name, the opening reads "I authorize my employer to deposit". For `stop`:

> Please stop depositing my pay. I understand I will be paid by another method my employer offers, once payroll has had reasonable time to act on this form.

The description calls it sample wording to check against state rules, not legal advice.

## Design

The convention is the government-style office form: numbered sections, labels over write-on spaces, a shaded office box. The idea is the **digit comb**: one character to a cell, so typed and hand-filled numbers read alike.

- **Typeface.** Atkinson Hyperlegible Next (Braille Institute, SIL OFL), static TTF from googlefonts/atkinson-hyperlegible-next: Regular, SemiBold, Bold. It tells 0 from O, 1 from l and I, 5 from S and 8 from B, the whole problem of copying bank numbers.
- **Type scale.** 18 pt Bold level-1 heading, "Direct deposit form". 12 pt Bold numbered section heads (level 2) and typed values. 10 pt SemiBold mixed-case labels; 10 pt Regular instructions, header lines and tick-box words. 10 pt authorization on 12 pt in two 92 mm columns (89.5 on A4), about 49 characters a line, and `instructions` in 110 mm, as ABS keeps lines to 110–115 mm. 9 pt tracked capitals for the payroll box and security line, as ABS allows office-use text.
- **Measures.** 0.5 in margins: text 190 × 254 mm on Letter, 185 × 272 mm on A4. Writing spaces 8 mm tall and tick boxes 4 mm, as ABS gives; the comb keeps ABS's 8 mm segmented-box height and widens its 4 mm cells to 5 mm for handwriting, so routing is 45 mm and account 85 mm. Both fill from the left, as handwriting does.
- **Header,** 13 mm, two columns. Left, about 89 mm: logo in a 12 × 20 mm box, then the title over the form number (9 pt). Right, 90 mm on A4: employer name (SemiBold), joined address, phone and email, three 10 pt lines on 12 pt leading (12.7 mm). At about 1.85 mm a character, 90 mm holds 48: the bounds (name 44; address 46, at most 48 once joined; phone 14 and email 30 with a separator, 47) keep each line inside it; a wider line warns.
- **Account panel,** 27 mm, two rows after a 6 mm number column. Row one: bank name (72 mm), then the deposit choice (92 mm): "The rest", "$" with a 32 mm space, "%" with a 16 mm space; at about 4 mm a handwritten figure, "1,250.00" and "33.5" fit. Row two: routing comb, 8 mm gap, account comb, checking and savings stacked (22 mm). Widest row: 6 + 72 + 92 + gaps = 174 mm, inside A4's 185.
- **The key.** A 10 mm strip above the first panel: an original drawing of a personal check's bottom edge, zeros for digits, bracketed "Routing number (9 digits)", "Account number" and "Check number: do not copy", the first two aligned with the combs. A check number run onto the account number is clerks' commonest error. Transit and on-us symbols are drawn shapes; the face lacks U+2446–2449.
- **Palette.** Black text and rules (0.5 pt lines, 0.75 pt combs), one ink blue (about `#1F3A5F`) for section numbers, its 10% tint for the payroll box. Nothing depends on colour; the blank photocopies cleanly.

Height budget on Letter, the tighter page (254 mm):

| Part | mm |
| --- | --- |
| Header | 13 |
| Instructions, two lines | 9 |
| 1 Employee: head, name, ID, department (88, 40, 47 mm) | 17.5 |
| 2 Action, one line | 7 |
| Key strip | 10 |
| 3 Accounts: head and net-pay note 9, three panels 81 | 90 |
| 4 Verification, one line | 7 |
| 5 Authorization: head 5, two columns of seven lines at 10 on 12 pt 30 | 35 |
| Signature, print name, date | 14 |
| Payroll box: received, entered by, prenote sent, effective date (always blank) | 15 |
| Security line | 4 |
| Gaps: six of 3 mm, four of 2 mm | 26 |
| **Total** | **247.5** |

That leaves 6.5 mm on Letter and 24.5 on A4; bounds and fixed wording keep it there.

## The blank

A **paper form**: every label over its rule or comb, every choice an empty box, three empty panels, the authorization with "my employer", and the payroll box. A typed form prints the same frame with only its typed panels, or three empty ones.

## Paper sizes

US Letter and A4, portrait, one page, measured in millimetres to fit both; A4 serves US employers' offices abroad.

## Fonts and scripts

Latin only, which covers Central European names. A Greek, Cyrillic or other name draws `typst::missing_glyph`.

## Security and example content

No real bank details: every routing number is `000000000` (prefix 00, check sum 0), account numbers are plainly fake and distinct (`000005550142`, `000005550187`, so the duplicate check passes), and a fixture with `000000001` shows the check-digit warning. The description and foot say the form belongs in a locked file, not email.

The example: Tern & Thimble Studio, an invented upholstery workshop, form PR-02. A new hire, Jordan Ellery, starts direct deposit: $150 to savings at the invented Kestrel Lake Credit Union, the rest to checking at the invented Thistledown Savings Bank, a voided check attached.

## To settle at build

- **Word.** Combs become fixed table cells; the check drawing rasters.
- **Fields no click reaches.** The ticked boxes need `qm.region` on each choice group.
- **Checks.** The static fonts' zero against O (else turn on its feature); the 1.85 and 2.2 mm character widths; the invented banks in FDIC BankFind and NCUA; `000000000` in the Federal Reserve directory.

## Open questions for the owner

1. Fixed authorization wording, as here, or a field an employer may override with its counsel's wording?
2. Fillable PDF fields (`qm.form-field`) on the blank? Typst text boxes have no comb flag, so typed digits would miss the cells.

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
