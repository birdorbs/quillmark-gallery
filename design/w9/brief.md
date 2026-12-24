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
| `taxpayer_number` | Part I | An enum of social security number, employer identification number and applied for, so a document gives one number, in the box it belongs to. The digits are split as the form splits them, because a box can show only a whole field. |

`applied_for` prints the words "Applied For", which the instructions ask for "in the space for the TIN". The IRS's file has no box for them, so the quill adds one between the two numbers.

Not fields: the signature and its date, which the signer writes by hand and for which the IRS's file has no box; and the crossing out of item 2 of the certification, which is a pen stroke. The form's description says both.

The engine cannot warn across fields, so three rules stand in descriptions alone: an LLC checks 3b only with tax code P; individuals and S corporations enter no exempt payee code; the name must match the number.

## The digit boxes

The IRS's boxes spread one digit into each printed cell. The engine has no such setting and sets a value as plain text, so digits at its usual size are struck through by the cells' dividers. Each digit box is sized instead to set its digits at 8.6 pt, a third of a cell each, and starts where the dividers fall between digits.

## Numbers in the example

No real number is used. The Social Security Administration never assigns the area number 000 (stated from general knowledge; its site was not reachable to quote), and the IRS's list of valid EIN prefixes (https://www.irs.gov/businesses/small-businesses-self-employed/how-eins-are-assigned-and-valid-ein-prefixes) holds no 00.

## Checks

`node scripts/form-mapping.mjs w9` proves `mapping.yaml`: the six pages picture identically to the IRS's at 150 ppi, and each box, filled alone with the longest value it should take, draws beside the printed words of its line and nowhere else. It paints with Quillmark's own renderer. Viewers draw form fields themselves: Chrome's was looked at through pdfium and poppler's through pdftoppm, and both keep the digits in their boxes.

## Word

The acroform backend writes PDF alone, so there is no Word file.

## Fields no click reaches

None: every field has a box.

## Fixtures

`minimal` (an individual), `maximal` (every box long, line 3b checked), `applied-for` (a trust with no number yet), `other` (the Other line and both exemption codes).
