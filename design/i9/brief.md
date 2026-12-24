# Form I-9

## The document's job

Every employer in the United States records, for each person hired, that it checked who they are and that they may work. The employee states their own details and status and signs; the employer examines documents, writes down what it saw and signs. The employer keeps the form and shows it to federal inspectors who ask.

## The form

The page is the government's own PDF, edition 01/20/25, expiring 05/31/2027, filled through the acroform backend. There is no plate and no design of ours. `provenance.yaml` records the source, its checksum, the basis for reuse, what the issuer says about copies and electronic use, and what was taken off the file. The file as downloaded is `source/i-9.pdf`. All four pages ship: the employer must give the employee the Lists of Acceptable Documents on page 2.

The blank is a **paper form**: the government's pages, empty, with their boxes still fillable in a PDF viewer.

## Who fills what

The form is for two people, with two more parts that are often unused, so the schema has four groups and each title says who fills it: Section 1 by the employee, Section 2 by the employer, Supplement A by a preparer or translator, Supplement B by the employer at a later date. The form's description says that neither fills the other's part. The engine has no notion of a person filling a part, so nothing stops one from doing so.

The two fill it days apart. The employee's PDF stays fillable, or the document is kept and Section 2 added to it.

## Fields

| Field | Why |
| --- | --- |
| Dates | `text` in the form's mm/dd/yyyy. A `date` would be checked, but the engine prints it as 2027-01-04, and this form prescribes its format. The cap is ten characters, which is all the schema language can check of a text: it has no pattern, so 13/45/2030 passes, and the form's description says that dates are not checked. `w4` does the same. |
| `social_security_number` | Nine digits without hyphens, as the form's nine cells ask. |
| `status` | An enum of the four boxes. `lawful_permanent_resident` carries its number, `authorized_to_work` its expiry and one of three numbers. Item 4 asks for one of the three. An enum within an enum would enforce that, and the engine refuses one, so each description says it instead. All three together pass without a warning, and so does none. |
| `documents` | An enum: List A, or List B and List C together. The instructions forbid recording both, so choosing one hides the other and warns about anything already entered there. List A has the form's three sets of lines. |
| `alternative_procedure` | The box for documents examined remotely. |
| `preparers`, `reverifications` | Arrays capped at the four and three blocks the pages hold. The instructions allow more on further sheets, which means a second document. The group's description quotes the instructions on whom not to reverify, and says how to use page 4 alone for a form already signed. |

The employee's name at the head of both supplements is Section 1's, bound to the same fields, so it is typed once. It prints there on an unused supplement too. An employer need not keep those pages if unused.

Not fields: the nine signatures, which are written by hand. USCIS's file has text boxes on those lines, whose own help text on Supplement A says "This field cannot be signed electronically. Please print and sign in ink." A typed name there could be taken for a signature, so the quill gives those lines no box. The dates beside them keep a box, bound to no field, for the signer to fill on the day.

On page 1 a box under a printed label begins 2 pt left of it, since the engine insets text by 2 pt, so what is typed stands under its label.

`additional_information` prints at 12 pt, larger than its neighbours, since its box is high and the engine offers no size; a lower box would cost it the lines.

The social security number is nine digits at 10.5 pt, two to a cell, because a box cannot spread them; no divider strikes one.

The engine warns of nothing across fields and matches no pattern: a date in the wrong order, or a first day of work before an expiry, passes.

## Letters outside Windows-1252

The engine draws a value in Helvetica with Windows-1252's letters and puts `?` for any other, with a warning; viewers that redraw the field drop such a letter or take it from another face. `Łukasz Nguyễn` prints as `?ukasz Nguy?n` in the engine's picture, and other viewers lose one or both letters. The name must match the legal name, so the name fields tell the writer to check the page. The field itself keeps the full text.

## Numbers in the example

No real number is used. The Social Security Administration never assigns the area number 000 (stated from general knowledge; its site was not reachable to quote). Document, A-, I-94 and passport numbers are zeros, with X where a letter stands. The example leaves the supplements empty, as they are for most new hires; `maximal` fills them.

## Checks

`node scripts/form-mapping.mjs i9` proves `mapping.yaml`. The pages picture as the source's at 150 ppi, but for 39 pixels along the edge of two check boxes, explained in `provenance.yaml`. Each box, filled alone with the longest value it should take, draws beside the printed words of its line and nowhere else.

## Word

The acroform backend writes PDF alone, so there is no Word file.

## Fields no click reaches

None: every field has a box.

## Fixtures

`minimal` (Section 1 alone, as the employee hands it over), `list-a` (a permanent resident, one List A document, examined remotely), `maximal` (an exchange visitor: item 4, three List A documents, four people who helped, and a rehire, a renewal and a second rehire).
