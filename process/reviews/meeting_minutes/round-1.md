# meeting_minutes 0.1.0, round 1

**Verdict.** Close, and well conceived: the agenda really does become the minutes, and the first page answers "what was decided, what do I owe" within ten seconds in the example. It is not ready, for two reasons. An action holding an ordinary long link prints the owners' names underneath the action text, on the very table the quill exists for. And the first page is silent about the one thing the brief says an absentee most needs to be told, that an item up for decision was not decided. Several smaller checks that the sibling agenda makes are missing here. Nothing looks abandoned: brief, five fixtures, provenance, references and preview are all there, `npm run check` passes and the references say `same`. I found no dead code.

**The agenda carried over.** Compared key by key in the two JSON Schemas, every agenda field has the same name, type, bound and values here. All seven agenda fixtures and the agenda's example render as minutes with only `$quill` changed, with no warning and nothing lost beyond the two fields the brief names. Filling in discussion, decision, actions and attendance needs only added keys. The promise holds.

## Must fix

1. **A long link in an action overprints the owner column.** `plate.typ:142` prints the gathered Action column with a bare `field-column`, while the same text under its item goes through `breaking` (line 197) and wraps properly. With a share link ending in 128 hex characters, the owner column collapses to a few points: "Tam Brodie", "Odalys Ferreira" and even the heading "Owner" lie under the action text, "Ferreira" splits as "Fer / rei / ra", and the table runs past the right margin (`critic/url2.md`). The kit warned in that case. In `critic/t.md`, with a 100-character token and a long owner name, the overlap came with no warning at all. AUTHORING, Plate 6: nothing overlaps. *Suggestion:* make it a `kit.column` whose cell is `breaking(qm.ink(action, "action"))`, and do the same for the owner. Add such a link to `maximal`.

## Should fix

1. **An item for decision that got none is missing from page 1.** `decided` (line 41) keeps only items with a decision. In the `draft` fixture, "Go or no go" ended with no decision, but the Decisions list shows Item 3 alone; "None recorded." is only down in the record. The brief says that this "is what a reader most needs to be told". With no decisions at all (`critic/nodec.md`) the first page has neither list, so an absentee cannot tell "nothing was decided" from "nobody wrote it down". *Suggestion:* list those items too, in the muted grey, as "Item 2: Go or no go. None recorded."
2. **"Approved minutes, Wednesday, December 2, 2026" reads as the date of approval.** Subtitle, page 1 (line 109). They were approved on December 9. *Suggestion:* "Minutes of Wednesday, December 2, 2026 · Approved", or "Approved minutes of …".
3. **An uncertain time passes in silence.** `hours` (lines 63 to 67) warns only when `read-time` is `none`. "2:00" alone, or "6:30" beside an end that does not read, prints as typed with no warning. The kit's README asks for one and the agenda gives one (`meeting_agenda/plate.typ:28`). An end equal to the start is not mentioned either. *Suggestion:* take over the agenda's branches.
4. **A next meeting dated before this one is not questioned.** `next_meeting.held_on: 2026-05-01` for a meeting on May 12 prints without a word, while `approved_on` has exactly that check. The usual cause is a mistyped year in December. *Suggestion:* warn at `next_meeting.held_on`.
5. **Actions under an item wrap beside empty space.** `outcome-actions` (line 193) reserves 1.9 in for owner and date whatever they need. In `critic/forty.md` all forty actions break to a second line with over an inch free, which adds about a page. *Suggestion:* an `auto` column with a cap, or a narrower fixed width.
6. **The label does not line up after a page break.** `maximal` page 6, top: "3, continued" stands level with the first action and ACTIONS is pushed a line below it, beside nothing. Page 9: "7, continued" stands beside an action with no label. *Suggestion:* keep an item's actions together with its decision while they are short, or give the continuation its own line.
7. **Ordinary names do not fit the owner column.** At 0.93 in, "Søren Vestergaard" (17 characters) takes two lines in `draft` while half of the Action column is empty; "The joint procurement working group…" takes six lines on every row in `maximal`. The alignment with the margin is worth keeping. *Suggestion:* leave the repeated name out of a row, or shorten it to one line, so only an owner's first row grows.
8. **A long run in `discussion` or an item's title leaves the paper without a warning.** `critic/t.md`: both run off the right edge, because neither goes through `breaking`. A mixed hexadecimal link does wrap, so this needs an unusual string, but the loss is silent. *Suggestion:* apply `breaking` to the title and the discussion too.
9. **The example does what its own description forbids.** `summary` says "do not list them here", and the example's summary repeats decisions 3 and 4 almost word for word directly above them. A model copies the example before it obeys the description. *Suggestion:* use it for what the lists cannot say, such as that the pilot's results were accepted, that delivery of the consoles is the risk, and that winter is untested.

## Polish

1. With one person owning 30 of 40 actions, the name repeats in grey on every row, and page 2 opens with a grey name and no bold one. A count at the first row ("Tam Brodie, 30") or a hairline only between owners would show the groups better.
2. The example is not the agenda plus additions: item 6, the time zone, the link and item 1's background are gone, and item 4's background is reworded. Priya Raman is "online" at a meeting that shows no link. Keep the agenda's words, so that the two pages prove the promise side by side.
3. "Unassigned, Jun 8" mixes grey and black in one phrase, and nothing marks an undated action. "No date" in grey would be a prompt.
4. The note taker's address in "Send corrections to…" is plain text. A `mailto:` link would be used.
5. `design/meeting_agenda/brief.md:64` still promises `apologies` where the schema has `excused`, and `next_meeting` as a date where it is an object. Bring that brief into line.
6. `breaking` is the same six lines in this plate and in `security_report`. It belongs in the report kit as a new function.
7. A converted agenda has no `status`, so the page does not say it is a draft. The brief says minutes "are a draft until the group approves them, and the page says which". Consider a default of `draft`, weighed against the bare blank form.

## Ten-second test

Passed on the example: summary, three decisions, then my name in bold with task and date, all above the middle of page 1. Failed on `draft` and `nodec`, for the reason in Should 1.

## Word and the form

Word reads as the same document; the last item moves to a third page, as the brief says. The form's order and labels are sound. The two fields that print nothing say so in their help.

## Renders looked at

In `/home/user/scratch/meeting_minutes/critic/`: example (2 pages at 110 ppi; both also at 200), blank, minimal, from-agenda, draft (2), a4 (2), maximal (12); my own nodec, forty (5), odd, t, url, url2, last; the Word file through LibreOffice (3); form-full. The seven agenda fixtures converted (`ag/`) were checked for warnings, not looked at.
