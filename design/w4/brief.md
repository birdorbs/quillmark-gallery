# Form W-4

## The document's job

An employee tells the employer how much federal income tax to withhold from each paycheck: on starting a job, and again whenever the answers change. The employee fills Steps 1 to 4, signs Step 5 and gives the form to the employer, whose payroll reads the filing status, the box in Step 2(c), the three amounts of Steps 3 and 4 that the tables need, and any extra withholding.

## The form

The page is the IRS's own PDF for 2027, created 12/17/26, filled through the acroform backend. There is no plate and no design of ours. `provenance.yaml` records the source, its checksum, the basis for reuse, the IRS's rules on substitutes, and what was taken off the file. The IRS's file as downloaded is `source/fw4.pdf`. The form is reissued every year, so the quill needs a new version each December.

The blank is a **paper form**: the IRS's pages, empty, with their boxes still fillable in a PDF viewer.

## Fields

| Field | Step | Why |
| --- | --- | --- |
| `first_name`, `last_name`, `social_security_number`, `street_address`, `city_state_zip` | 1(a), 1(b) | One field per box. |
| `withholding` | the exemption box | An enum, `withhold_tax` or `claim_exemption`. An employee who claims exemption completes Steps 1(a), 1(b) and 5 and no other. So everything of Steps 1(c) to 4 lives under `withhold_tax`: choosing the exemption hides it, keeps it off the page, and warns about any answer already there. |
| `filing_status` | 1(c) | An enum of the three boxes. |
| `two_jobs_total` | 2(c) | The one part of Step 2 the certificate records. |
| `credits` | 3 | `qualifying_children_amount` and `other_dependents_amount` are the amounts the form prints, not counts, since the boxes are for amounts, and the keys say so. Each refuses less than one person's credit, 2,300 and 500, so a count typed for an amount is an error; none is a blank. `total` is typed; see below. It refuses less than 20, above any count of dependents and below any credit worth claiming, since line 16 of the worksheet can be a small amount. |
| `other_adjustments` | 4 | Whole dollars, blank when unanswered. Nothing is counted here and a few dollars a paycheck is a real answer, so the least is 0. |
| `employer` | Employers only | A group of its own, named as the employer's part. The first day of employment is `text` in mm/dd/yyyy, as every date in `i9`: the engine prints a `date` as 2027-01-04, and the schema has no pattern to check a text by, only its ten characters. |

An amount is `integer?`, so an unanswered box stays empty where an `integer` would print 0. Cents are not offered: the engine prints a number as it is, so $25.50 would read 25.5.

**What is not computed.** The form asks for Step 3 to be the sum of 3(a) and 3(b). The acroform backend has no plate and puts one field in one box, so nothing can be added up, and this breaks the gallery's rule against a field that another determines. The description of each amount gives the arithmetic instead. Counts of children cannot be offered either, since the box prints the amount. The amounts are not limited to multiples of $2,300 and $500: no type says "a multiple of", and nothing warns when the total is wrong. Amounts print without separators, `126400`.

**The boxes** begin 2 pt left of the printed label above them, since the engine insets text by 2 pt, so what is typed stands under its label. The engine takes the size from a box's height: 13.5 pt gives the names, the date and the EIN one size; 12.2 pt is the most the two rows of Step 3 leave an amount, and all six amounts share it; the employer's box is as high as two lines of about that size need.

**The worksheets** on pages 4, 5, 6 and 7 have 79 boxes. They are the employee's own reckoning, marked "Keep for your records", and the certificate takes only their results. Asking for 79 more fields, most of them sums the engine cannot do, would bury the certificate. Their boxes stay in the finished PDF, unbound and named by worksheet and line, to be filled there as in the IRS's file. The description tells the employee to give the employer page 1 and keep those pages back.

Not fields: the signature and its date, written by hand, for which the IRS's file has no box.

## What is not checked

The engine has no required field and no pattern: a blank address or filing status, a social security number with a digit missing or no hyphens, and an impossible date all print without a warning. The description asks for the page to be read before it is signed.

A social security number is `000-12-3456` here, three parts in `w9` and `000123456` in `i9`, as each page asks. They settle on one shape when the engine can space digits over cells.

## Letters outside Windows-1252

The engine draws a value in Helvetica with Windows-1252's letters and puts `?` for any other, with a warning; viewers that redraw the field drop such a letter or take it from another face. `Łukasz Nguyễn` prints as `?ukasz Nguy?n` in the engine's picture, and other viewers lose one or both letters. The name must match the social security card, so the name fields tell the writer to check the page. The field itself keeps the full text.

## Numbers in the example

No real number is used. The Social Security Administration never assigns the area number 000 (stated from general knowledge; its site was not reachable to quote), and the IRS's list of valid EIN prefixes (https://www.irs.gov/businesses/small-businesses-self-employed/how-eins-are-assigned-and-valid-ein-prefixes) holds no 00. The example is one of a married couple with two jobs, two children, one other dependent: 2 × 2,300 + 1 × 500 = 5,100.

## Checks

`node scripts/form-mapping.mjs w4` proves `mapping.yaml`: the eight pages picture identically to the IRS's at 150 ppi, and each box, filled alone with the longest value it should take, draws beside the printed words of its line and nowhere else.

The worksheet boxes are not bound, so that script does not reach them. They were filled once each with its own line number and looked at.

## Word

The acroform backend writes PDF alone, so there is no Word file.

## Fields no click reaches

None: every field has a box.

## Fixtures

`minimal` (Steps 1 and 5 alone), `maximal` (every box long), `exempt` (the exemption).
