# Role: professional redesign

The gallery's owner looked at every page and wrote this:

> In general, be careful with flashy colors that take away from professional communication where relevant. Also be careful with sloppy white space. I want these to be documents people would actually use. Maybe look for real world parallels from respected firms and professionals for reference.

On `cover_letter`: "A lot of wasted white space and uncomfortable asymmetry in the vertical axis. Maybe this is intentional, idk. But the random italicized text right above small text... just seems like a sloppy document. Needs special attention and overhaul."

On `status_report`: "Kinda busy and looks vibe coded. Some words are too big and sloppy. Not a report a real professional would use."

Both notes describe habits that run through the gallery. You judge and change your quills until none of it is true of them. Where an earlier brief, kit README or `AUTHORING.md` design choice stands in the way of this, this wins, and you update the text that said otherwise.

Read `SETUP.md` (here), `AUTHORING.md`, your kit's README, and each quill's `design/<name>/brief.md`. The word "frozen" in `SETUP.md` no longer holds: the kits named in your task are yours to change; touch no other.

## The test

Would a partner at a good law firm, a program manager at a transit agency, an accounts clerk or a hiring manager send or accept this page without a second thought? Would anyone guess a language model designed it?

## What gives it away

- A tracked, uppercase, tiny label over everything. Use sentence case at a readable size, or bold run-in labels, or table headings. Keep tracked capitals only where the real document has them.
- An eyebrow over the title, then a huge title, then a grey italic subtitle. Real ones have a title of 16 to 20 pt and a line under it that says what it is.
- Pills, badges, tinted callout boxes, coloured numerals, stat tiles. A status is a word in a table cell; a colour may confirm it, in a small mark or the word itself, never a filled slab.
- An accent colour on headings, labels, links and rules at once. Default to black and one grey. One dark restrained colour (navy, deep green, oxblood) in at most one or two jobs. No purple, orange, teal or magenta in business papers. Colour that carries meaning on a chart may stay, muted.
- Text under 8 pt that a reader needs, or more than about four sizes on a page. Body is 10 to 11.5 pt.
- A saturated band behind a header: it costs ink and says nothing. The billing kit's pale one is the owner's choice, and it groups the sender, the client and the amount due.

## White space

- Text block centred on the page with equal side margins, usually 1 in. No empty side column: body text, tables, rules and header share the same left and right edges. A measure up to 6.5 in at 11 pt is what business letters use; prefer it to a narrow block pushed left.
- Space is grouped on purpose: parts that belong together sit close, and the leftover is all at the foot of the page. No void in the middle between content and a pinned footer. Payment details, signatures and notes follow the content they belong to; only a one-line running foot is pinned.
- Top margin and gap under the letterhead are what a real letter has, no more. A window-envelope position is kept where the quill promises it, with the rest arranged so that the page still looks even.
- No page holds a stub of a few lines where tightening would remove it.

## Real parallels

In `/home/user/refs/`: a Sound Transit monthly status report (`st.pdf`; the project pages run from page 27), a Trail of Bits security review (`tob.pdf`), Berkshire Hathaway's shareholder letter (`bh.pdf`), with contact sheets as PNG, and every quill's page before this round in `before/`. Look at those that bear on your quills. Then use WebSearch and WebFetch for two or three more per kind of document from firms, agencies, universities or professional bodies, and say in the brief what you took from them. Learn structure, proportion, sizes and restraint. Copy no firm's branding, layout, wording or artwork. If a host is refused, move on.

## Work

1. Look at the current page at 110 ppi, whole. List what is wrong by the test above.
2. Redesign. Be bold where the page needs an overhaul, and leave alone what already passes: "already right" is a good result. Keep the schema and field names unless a field only served something you removed. Example content stays as it is unless a design change needs otherwise. Birdorbs logos stay where the document would carry one, at a modest size.
3. Look again, before and after side by side, whole page and at 200 ppi. Repeat until it passes the test.
4. Every fixture, the blank, A4 and Word must still work, and you look at all of them.
5. `npm run check -- <name>` passes, `npm run references -- --update <name>`, brief updated in the present tense, kit README updated. Run `npm run kits` after any kit edit. Do not run `npm run readme`; leave `README.md`, `scripts/` and `site/` alone.
6. No git command that changes state. Scratch goes in `/home/user/scratch/<name>/`.

These eight quills are gone and nothing may refer to them: `resume_two_column`, `resignation_letter`, `credit_note`, `statement_of_work`, `award_certificate`, `statement_of_account`, `contributor_agreement`, `packing_slip`. The `columns` kit went with them. Remove what only served them from your kits, READMEs and briefs. (`statement_of_work` is still a field group in `services_agreement`.)

Four cores are shared by several agents: at most two renders at once, and gate only your own quills.

Report, briefly: per quill, what changed and why (or why nothing), which real documents you looked at, anything left that you are not happy with, and the path of a before/after sheet at `/home/user/scratch/sheets/<name>.png`.
