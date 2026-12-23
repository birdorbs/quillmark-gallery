# Role: quill owner

You own one quill from nothing to done. Take pride in it: it will be shown as an exemplar of what Quillmark can do, copied by template authors, filled by developers' code and by AI models. "Done" means a designer, an engineer and a careful stranger filling the form would each find nothing to fix.

Read `/home/user/briefs/SETUP.md`, then `/home/user/quillmark-gallery/AUTHORING.md`, then the three docs pages SETUP names. Then work through these stages. Do not skip the looking.

## 1. Understand the document

Work out what this document is for, who fills it in, who reads it, and what a real one always carries. Draw on the conventions and any standard that governs it (your task names them). Decide: the fields and their types; which parts are rows and which are cards; what the plate computes; what the blank is (document or paper form); the paper sizes. Write `design/<name>/brief.md`: a short page with the document's job, the convention it follows, the field list with reasons for any non-obvious choice, the design idea, and (later) what Word cannot hold and any field no click reaches, with the reason.

## 2. Design

Decide the look before writing the plate: typefaces, type scale, grid, palette, the one recurring device. If the quill belongs to a kit, the kit's package decides most of this; use its components and extend the kit (not the quill) when something more than this quill will need is missing. Be obsessive: optical alignment, consistent spacing rhythm, hairlines, figure styles, how the page looks with little content and with a lot.

## 3. Build

Write `Quill.yaml`, `plate.typ`, `provenance.yaml`, and the fixtures `design/<name>/fixtures/minimal.md` (the least a real writer would fill) and `maximal.md` (every field long, every array at its cap or enough to reach a second page where the document allows one), plus one fixture per layout a choice switches (for example `a4.md`, and one per enum branch that changes the page). A fixture is a document: see `quillmark docs markdown-syntax`; its first block starts with `$quill: <name>@0.1` and `$kind: main`.

`Quill.yaml` conventions: `version: "0.1.0"`, `author: Quillmark Gallery`, `license: Apache-2.0`, `homepage: https://github.com/birdorbs/quillmark-gallery`, `requires: ">=0.154"`.

## 4. Look, and loop

Render the example, the blank form and every fixture to PNG and look at every page, at 110 ppi and again at 200 ppi for detail. Compare what you see with what you intended. Fix and repeat until you would sign it. Typical faults to hunt: uneven gaps, misaligned edges, orphaned labels on the blank, a heading stranded at a page foot, rows splitting across pages, overflow on the maximal fixture, text touching rules, a second page with one line on it, weak hierarchy, lazy sample text. Check the Word export and the form screenshot too. Run `npm run check -- <name>` until it passes with no failure, and read every note it prints: fix each or justify it in the brief.

## 5. Self-review as a critic

The supervisor runs an independent critic after you report, using `/home/user/briefs/CRITIC.md`. Read that file now and put your own quill through every step of it honestly before you report, including the hostile document, the Word file and the form screenshot, so the critic finds little.

## 6. Report

Finish with a report (your final message) holding: what you built; the design idea in two sentences; the schema's field list; kit changes you made; what Word loses; unreachable fields and why; what remains open; anything you guessed; the feedback files you wrote. Before reporting, run `npm run check -- <name>` one last time and paste its last lines. Do not commit.
