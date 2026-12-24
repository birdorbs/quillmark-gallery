# press_release 0.1.0, round 1

This is a handsome release and close to good: the headline is the largest thing, the dateline is correct, the contact stands beside the first paragraph, and the embargo on page one cannot be missed. It is not good enough yet because the embargo weakens exactly where it is needed most. On later pages it falls from a solid band to one line of 7.8 pt type, and it is missing from the PDF's title. A long word in the headline runs off the sheet with no warning. A release that names no one to call passes in silence. And for the journalist on a phone, the number, email and picture link are the smallest text on the page and none of them can be tapped.

## The tests

| Test | Result |
| --- | --- |
| Embargo, first glance | Excellent: a full-width band, time, zone, weekday, date, "Not for publication, broadcast or posting before then" |
| Embargo, later pages | Present above the headline, but as small running type (Must fix 2) |
| Midnight | US "midnight", A4 "00:00", both warned. 00:01 prints "12:01 a.m." and "00:01" |
| No time, no zone | Each warned; the band says "Embargoed" alone when there is no time |
| Weekdays | March 17, September 1, October 5 and October 13 2026 checked by hand: Tuesday, Tuesday, Monday, Tuesday, as printed |
| Two-line city | Folded to one line with an engine warning; a long city and region wrap cleanly |
| Long headline word | 36 letters fit; a 58-letter one is cut off by the sheet (Must fix 1) |
| No quotation | Sound |
| Ten paragraphs | Two pages, "more" and the page count right; paragraph ten moves over with the About |
| Three contacts | Sound, even with long names and titles |
| Logo | Sound for a mark and for a wide strip; see Should fix 1 |

## Must fix

1. **A long headline word leaves the page without a word of warning.** `plate.typ`, the headline block. "Llanfairpwllgwyngyllgogerychwyrndrobwllllantysiliogogoch station reopens" is cut off at the right edge of the sheet and the rest is lost. `brief.md` lists it under Limits, but the writer never sees the brief, and AUTHORING says nothing falls off the page. German compounds and web addresses make it plausible. The email column has the same failure: a local part of about 37 letters, or a long picture host, runs into the margin and off the sheet. Suggestion: measure the longest word of the headline and step the size down to fit, or at least `qm.warn("headline", ..)`; do the same for contacts and pictures.
2. **The embargo is easy to miss from page two on.** `running:` in `plate.typ`. The brief asks for an embargo impossible to miss, and argues that "pages part". Page 2 of `maximal` answers with a single line the size of the page number, in dark red that prints as dark grey, with no fill. On a phone it is about 5 pt. Suggestion: repeat a slim solid band across the head of every later page, same words, same white on oxblood, with the headline and page number below it.
3. **The embargo is absent from the PDF's title.** `kit.sheet(title:)`. The title is the headline alone, which is what shows in a browser tab, a mail preview and a newsroom's file list: the news, with no hint that it may not be used. Suggestion: under an embargo, "EMBARGOED until 9 a.m. Eastern Time, March 17, 2026: Commission clears repair…".
4. **No contact, no warning.** A release with no `contacts`, or a contact with neither phone nor email, renders clean. The contact is one of the four things the brief says a reporter asks of the page. Suggestion: once there is a headline or text, warn at `contacts` when none can be reached.

## Should fix

1. **With a logo, the sender nearly disappears.** `embargoed`, top. The mark stands alone at the left and "Calder & Wynn" prints at 7.8 pt over in the narrow column, smaller than anything a reader would look at. Few marks are self-explanatory. Suggestion: set the name in the nameplate face beside or beneath the logo, and offer to leave it off only for a logo that contains the name.
2. **Phone, email, pictures and website are not links.** The example’s PDF holds no link at all; a link typed in the text does work. A journalist reading on a phone must retype a telephone number set at about 5 pt effective size. Suggestion: `mailto:`, `tel:` and `https://` links that keep the look unchanged, for the contacts, the pictures line when it is an address, and `from.website`.
3. **The practical column is too small for its job.** Contact details are 7.8 pt grey under 6.6 pt labels, the smallest text on the page for what the brief calls the fourth question. Suggestion: near-black at 9 pt for the phone and email at least; the column has room below it on every page I rendered. A slightly larger size will break more addresses at the @, so test `press@tidewatertransit.example`, which already splits.
4. **The dateline warning insists on something that is not always true.** An embargo to 11:59 p.m. Monday for news dated Tuesday warns "Give October 5, 2026, the day the news is out", which is wrong. So does 00:01 GMT on the 6th for a release dated the evening of the 5th in New York. Suggestion: stay silent when the dateline is one day off and the hour is within a zone's reach of midnight, or word it as a question: "The embargo lifts on October 5 and the dateline says October 6. Check that both are meant."
5. **Headline lines are not balanced.** `minimal` breaks "Pell River Library to stay open on / Sundays"; `maximal` ends on "above a clinic" after two full lines. At 26 pt a one-word second line is the first thing seen. Suggestion: shrink the measure of a two-line headline until the lines even out.
6. **Word shows the example's nameplate and headline in italic**, through LibreOffice, wherever the name holds an "&"; `embargoed`, whose name prints in sans, and `maximal`, whose name has none, come out upright. The document's XML does not ask for italic, so this may be LibreOffice confusing the two embedded cuts of Newsreader 72pt. It was not checked in Word itself. Suggestion: test in Word, and if it cannot be, drop the italic ampersand on this quill or record it in the brief, which does not mention it.
7. **Long email and picture addresses break mid-word in Word** ("press/fen / ner-street"). The brief records it, but it is the example's own link, on the default page. A shorter sample address would at least keep the first impression clean.

## Polish

1. **The label "News release"** at 6.6 pt is the only statement of what the document is; on a phone it is decoration. A size up, or joined to the release line, would earn its place.
2. **AP month names.** The page prints "September 14" where AP writes "Sept. 14". The choice is reasoned in the brief; the help for `date` should tell the AP-minded writer that the month is always spelled out, since the help for `region` and `headline` leads them to expect AP.
3. **Two zones.** The help for `time_zone` could show the useful case of news that crosses an ocean: "Eastern Time (2 p.m. GMT)". It fits the 40 characters.
4. **The end mark sits tight** when there is no About paragraph (`minimal`): about two thirds of the space it has elsewhere.
5. **A text that opens with a list or a heading** leaves "NORFOLK, December 24, 2026 —" hanging. The body help says what the first paragraph should hold; a clause saying "start with a sentence, not a heading or a list" would prevent it.
6. **The last page of a ten-paragraph release** holds one paragraph, the About and ###. That is sound, but page one stops 100 pt short of its foot when it is not under embargo; the kit's keep rule is generous here.

## Against releases that do this well

From general knowledge, not looked up: museum, university and space agency releases share the headline-first order, a contact near the top and a boilerplate set apart. This one matches them and is calmer than most. What they do better is make contact and picture links live, print the sender's name at reading size next to its logo, and repeat EMBARGOED loudly on every sheet.

## What holds

`npm run check` passes. The sample story is well written, plausible and dated right (June 23 2026 is a Tuesday, June 27 a Saturday). Both papers switch date order and clock correctly. Tables, lists, headings and block quotations hold. Contacts are read before the story in the PDF's structure, not lost at the end. The schema's variant makes an embargo without its two facts hard to write, and the help for headline, region and quotations teaches the form. The plate reads top to bottom and reuses the kit. Provenance is true and complete.

## Renders looked at

Example at 110 and 200 ppi, blank, `minimal`, `maximal` (both pages), `embargoed`, `a4`; Word through LibreOffice for the example, `embargoed` and `maximal`; the form; page 1 at phone width and page 2 in grey. My own, in `/home/user/scratch/press_release/critic/`: `ten`, `ten-imm`, `noquote`, `twolinecity`, `longcity`, `midnight`, `mid-a4`, `us0001`, `notz`, `nountil`, `daydiff`, `listfirst`, `long2`, `nocontact`, `headonly`, `biglogo`, `hostile`, `noreach` (a name with no phone or email; read for warnings). `embtoday` and `ny-gmt` were read for their warnings only.
