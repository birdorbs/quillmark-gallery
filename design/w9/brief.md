# Form W-9

## The document's job

A person or business that will be paid gives its correct taxpayer identification number (TIN) to the payer, called the requester, who needs it to report the payment to the IRS. The payee fills it in, signs it and hands it to the requester; it never goes to the IRS. The requester reads the name, the classification and the number, and checks for a signature.

## The form

The page is the IRS's own PDF, Rev. March 2024, filled through the acroform backend. There is no plate and no design of ours. `provenance.yaml` records the source, its checksum, the basis for reuse, the one rule the IRS states about substitutes, and what was taken off the file. The IRS's file as downloaded is `source/fw9.pdf`.

The blank is a **paper form**: the IRS's page, empty, with its boxes still fillable in a PDF viewer.

## Fields

The order is the form's, line 1 to Part I, and every description names its line.

| Field | Line | Why |
| --- | --- | --- |
| `name`, `business_name` | 1, 2 | `text`. |
| `tax_classification` | 3a, 3b | An enum of the seven boxes, so only one can be checked. Its variants hold what one box asks for: `llc_tax_code` (C, S, P) under `limited_liability_company`, `other_classification` under `other`, and `foreign_owners`, line 3b's box, only under the three classifications the form allows it for. |
| `exempt_payee_code`, `fatca_code` | 4 | Enums of the codes the instructions list, each explained in the description, so a code the IRS does not define cannot be entered. |
| `street_address`, `city_state_zip` | 5, 6 | The form's two lines. The gallery's `address` of free lines would not fit two separate boxes. |
| `requester` | beside 5 and 6 | `text` of lines, optional as on the form. |
| `account_numbers` | 7 | One line, optional. |
| `taxpayer_number` | Part I | An enum of social security number, employer identification number and applied for, so a document gives one number, in the box it belongs to. The digits are split as the form splits them, two or three short fields, because a box can show only a whole field. A field for each digit would fill the cells exactly and ruin the form for a person. |

`applied_for` prints the words "Applied For", which the instructions ask for "in the space for the TIN". The IRS's file has no box for them, so the quill adds one between the two numbers.

Not fields: the signature and its date, which the signer writes by hand and for which the IRS's file has no box; and the crossing out of item 2 of the certification, which is a pen stroke. The form's description says both. Nor are the words "Not Applicable", which a requester may write on the FATCA line, and "NEW" at the top for a changed address, which an ordinary filer never needs or writes by hand.

`applied_for.wording` is a field to be left alone. It exists because a box prints only a field, and its default is the IRS's own two words.

The engine has no required field, no pattern and no rule across fields, so all of this prints without a warning, and descriptions alone speak of it:

- a blank line 1, though an entry is required;
- an LLC with no tax code, or with line 3b checked under a code other than P;
- an exempt payee code for an individual or an S corporation;
- a number with a digit missing or a letter in it, or one that does not match the name.

## The boxes

Each line's box begins 2 pt left of the printed line number, since the engine insets text by 2 pt, so what is typed stands under the number. The requester's box is as high as sets three lines at the 9 pt of the other lines; a longer address shrinks.

## The digit boxes

The IRS's boxes spread one digit into each printed cell, 14.4 pt wide. The engine sets a value as plain text, 12 pt at most, from the left of its box. What was tried, looked at in the engine's picture, pdfium and poppler:

| Attempt | Result |
| --- | --- |
| Binding a part of a value (`ein_last_7.0`, `[0]`, `0..3`) | Refused: `acroform::dangling_binding`. |
| `comb`, `align`, `font_size` on a box | Ignored without a word. |
| One field for the whole number in one box | The run is 58 pt wide over cells that span 158 pt: it covers the middle group and strikes the printed dashes. |
| Digits at 8 or 8.6 pt, centred, three to a cell | Clear in the engine's picture, small, and struck in pdfium, which picks 9 pt. |
| Digits at 12 pt, centred | Dividers run through the first and last digit of the groups of three and seven. |
| A space or two typed between digits | One digit per cell, and a number no payer's software can read back. |
| Seven boxes over an array of seven digits | One digit per cell, and a list of seven rows to type a number into. |
| Digits at 12 pt, started where the dividers fall between digits | Taken. |

At 12 pt two digits are 13.3 pt wide and all but fill a cell. Groups of two and four sit centred. A group of three or seven has a divider through its middle digit when centred, so it starts 3 pt to the left of centre, and every divider falls between digits or grazes the edge of one. The schema's description says that the digits stand side by side. The cure is a comb field, which would also allow one field for a whole number; the request is in the feedback on Quillmark.

A social security number has three shapes in this family: three parts here, `000-12-3456` in `w4`, whose box is open, and `000123456` in `i9`, whose nine cells hold no hyphen. They settle on one when the engine has combs.

## Letters outside Windows-1252

The engine draws a value in Helvetica with Windows-1252's letters and puts `?` for any other, with a warning; viewers that redraw the field drop such a letter or take it from another face. `Łukasz Nguyễn` prints as `?ukasz Nguy?n` in the engine's picture, and other viewers lose one or both letters. The name must match the tax return, so the name fields tell the writer to check the page. The field itself keeps the full text.

## Numbers in the example

No real number is used. The Social Security Administration never assigns the area number 000 (stated from general knowledge; its site was not reachable to quote), and the IRS's list of valid EIN prefixes (https://www.irs.gov/businesses/small-businesses-self-employed/how-eins-are-assigned-and-valid-ein-prefixes) holds no 00.

## Checks

`node scripts/form-mapping.mjs w9` proves `mapping.yaml`: the six pages picture identically to the IRS's at 150 ppi, and each box, filled alone with the longest value it should take, draws beside the printed words of its line and nowhere else. It paints with Quillmark's own renderer. Viewers draw form fields themselves: Chrome's was looked at through pdfium and poppler's through pdftoppm, and both keep the digits in their cells.

## Word

The acroform backend writes PDF alone, so there is no Word file.

## Fields no click reaches

None: every field has a box.

## Fixtures

`minimal` (an individual), `maximal` (a brokerage LLC taxed as a partnership, giving the form to a foreign investment partnership it owns a share of, so that both exemption codes and line 3b can all be true), `applied-for` (a trust with no number yet), `other` (the Other line and both exemption codes).
