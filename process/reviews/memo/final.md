# memo 0.1.0, final review

Counts: **Must fix 1, Should fix 1, Polish 3.** The example, blank, four fixtures and two new memos were looked at.

## Must fix

1. **In a list of seven or more, a long address prints over the name beside it.** `to` with `christopher.montgomery@physics.stateuniversity.example` (54 characters, the bound is 60) as the first of seven overprints `ana.ruiz@..` in the second column, and also drops half a line out of step with it. Neither address can be read, and nothing warns. `cc` uses the same code. The brief's limit, "longer than about 65 characters", holds only for a single column; two columns hold about 40. Cause: `person` and `roll` in `plate.typ` offer no break in a word. Let a word wider than its column break, first after `@`, and correct the brief. Shown by `/home/user/scratch/final/memo/e/mails.md`.

## Should fix

1. **A memo without a subject is not told so, and the warning it can get names the wrong field.** With no `subject` and no heading, nothing is said. With a heading in the text the only message is "not PDF/UA-1: the first heading must be of level 1", at `main.body`; the text is right and the subject is what is missing. Warn on `subject` once there is text. Shown by `memo/e/nosubj.md` and `memo/awkward.md`.

## Polish

1. **A footnote leaves the hanging edge.** Its rule and note start at the page's left margin, under the labels, while all text hangs 72 pt in (`memo/awkward.md`).
2. **A long organization name makes a five-line stack** at the top right and pushes the heading down (63 characters; four lines at 58 in `maximal`). The help could say that about 20 characters fit a line.
3. **Greek names print in the label face**, Hanken Grotesk, among serif names, with no warning. Cyrillic draws the engine's missing-glyph warning, which is right. The brief does not say which scripts the memo holds.

## What holds

Facts: every weekday and date in the example and fixtures is right (March 23, March 30 and April 6, 2026 are Mondays; May 26 follows Memorial Day; July 3 and May 15 are Fridays). `check` passes and references say `same`. Word opens as the same document. The form is short and its words led me right. Provenance and the catalogue line are true.

Earlier review: forty long recipients now break between pages and none is lost; `##` and `###` are both italic; `marking` takes 60; `cc` has the shape of `to`; the attachments' numbers align left; the running head keeps its dot with what follows. Nothing has come back.

## For the page-design review

- Numbers in a list in the text align right and stand 2 pt off the edge that the attachments' numbers keep.
- In a two-column roll of long titles the names run together: a little space between rows would separate them (`distribution`).
