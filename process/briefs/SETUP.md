# Working setup for gallery agents

You are working in `/home/user/quillmark-gallery`, a new repository of Quillmark quills (document templates). Read `/home/user/quillmark-gallery/AUTHORING.md` first and in full: it is the standard you are held to.

## Tools

- The CLI: `/home/user/bin/quillmark` (the released quillmark 0.207.0 the repo pins, engine 0.154.2). Run `export PATH=/home/user/bin:$PATH` at the start of every shell command that needs it (shell state does not persist between commands).
- Docs, offline: `quillmark docs creating-quills`, `quillmark docs quill-yaml-reference`, `quillmark docs typst-backend`, `quillmark docs markdown-syntax`, `quillmark docs wrapping-typst-templates`, `quillmark docs make-quill`, `quillmark docs README`. Read the first three before writing a schema or plate. Plates compile against Typst 0.15.
- Gate: from the repo root, `npm run check -- <name>` (lint + `check --strict` + fixtures + Word + regions). `npm run kits` syncs kit packages into member quills.
- Render to look at: `quillmark render quills/<name>/0.1.0 -o /home/user/scratch/<name>/example.png --ppi 110 --today 2026-12-23` (one PNG per page; add `--blank` for the blank form, or a fixture path for a document). Then LOOK at each PNG with the Read tool. Use `--ppi 200` and look again when checking fine detail. Keep renders in `/home/user/scratch/<name>/`, never inside the quill directory.
- Word: `quillmark render quills/<name>/0.1.0 -o /home/user/scratch/<name>/example.docx`, then `soffice --headless --convert-to pdf --outdir /home/user/scratch/<name>/docx /home/user/scratch/<name>/example.docx` and `pdftoppm -r 60 -png <pdf> <stem>` to look at it. LibreOffice's rendering is a rough stand-in for Word.
- The form in the app: `node /home/user/tools/form-shot.mjs /home/user/quillmark-gallery/quills/<name>/0.1.0 <name> /home/user/scratch/<name>/form.png` writes a screenshot of the editor form beside the page (`form-full.png` holds the whole form when it scrolls).
- Reference comparison for a port with a PDF source: `node /home/user/quillmark-gallery/node_modules/quillmark/skill/scripts/compare.mjs <source.pdf> <render.pdf> --tolerance 1`; `intake.mjs` in the same directory measures a source PDF.
- Existing quills worth reading as examples of the engine's idioms: `/home/user/quillmark-js/playground/quills/` and `/home/user/quillmark/crates/fixtures/resources/quills/`.
- Fonts: fetch OFL fonts as static TTF/OTF files from `https://raw.githubusercontent.com/google/fonts/main/ofl/<family>/` (use the `static/` instances where the family is variable; if the google/fonts directory holds only a variable font, fetch static instances from the family's own GitHub release instead) together with its `OFL.txt`. Variable fonts do not work. Keep the files whole and unmodified. Check `OFL.txt` for a Reserved Font Name and record it in `provenance.yaml`.
- Network: only some hosts are reachable (github.com, raw.githubusercontent.com, packages.typst.org, fonts.google.com, npm). If a host is refused, do not retry or probe; work from what is reachable and say what you could not read.

## Rules

- Do not run `git commit`, `git push`, `git checkout`, `git stash` or any other git command that changes state. The supervisor commits. Do not touch quills, kits or design folders other than the ones your task names, except as your task says. Other agents are working in the same checkout at the same time.
- Do not create or edit files inside another quill's directory. If a kit package needs a change, edit `kits/<kit>/package/` and run `npm run kits`; say in your report exactly what you changed in the kit and why, since sibling quills depend on it.
- No third-party template files, sample text or decoration. Conventions and published standards are fine; a vendor's file is not. Record everything in `provenance.yaml`.
- Never paste a comment into a plate that narrates history ("changed X", "fixed Y"). Comments are rare and state what the code cannot.

## Feedback on Quillmark itself

While you work, note every place the engine, the CLI, the docs or the editor form got in your way, surprised you, or could not express what the document needed. Write each as its own file `/home/user/feedback/<quill>--<short-slug>.md`:

```
---
area: engine | cli | docs | editor | docx | typst-helper
severity: blocker | friction | papercut | idea
quill: <name>
title: <one line>
---
What happened (with the smallest reproduction you have), what you expected, what you did instead, and what would have helped.
```

Be concrete and honest; five precise entries beat twenty vague ones. Do not invent friction you did not hit.

## The exemplar

`quills/invoice/0.1.0/`, `kits/billing/` and `design/invoice/` are the first finished quill and kit. Read them before you start, as the worked example of the standard: how the brief is written, how fixtures are laid out, how a kit package and its README are organised, how `provenance.yaml` is filled. Match their level of care, not their look.

## Kits that use kits

`kits/money/` (currencies and number formatting) and `kits/cards/` (sheets of cards, one page per row, QR codes) are utility kits with no typeface or design of their own. A kit lists the kits it imports as `uses: [money]` in its `kit.yaml`; a quill that needs more than one kit names them as `kits: [..]` in `provenance.yaml`. `npm run kits` then vendors all of them. If one of the two is not there yet, another agent is building it right now.

## Speed

Four cores are shared by several agents. Keep each script you write to about a minute, run independent renders side by side but at most 2 or 3 at once, and gate only your own quills (`npm run check -- <name>`).

## Frozen kits

`billing`, `money`, `cards`, `report`, `letter` and `resume` are frozen: read the kit's `README.md` in full first, it is written for you. Build from its components; never copy one into a plate. A kit may gain a new function or a new optional parameter whose default leaves every existing page unchanged. It may not change what an existing call draws. After any kit edit, run `npm run kits`, then `npm run references -- <member>` for every finished member of that kit; each must say `same`. If you believe a frozen component is wrong, leave it and say so in your report. Another owner may be working in the same kit at the same moment: re-read the file just before you edit it, make small additive edits, and never revert lines you did not write.

## Owning more than one quill

Take them one at a time, each through every stage of `OWNER.md` to done, before starting the next. Each has its own brief, fixtures, looking and self-review; the second does not get less care because the first is finished. A family shares its vocabulary (same field name, same meaning, same order) but each document has its own reason for its layout, so do not ship one page with the title changed.

When a quill is done, make its references and preview: `npm run references -- --update <name>`.
