# Role: fixer

A critic has reviewed a gallery quill and written findings. You take the quill over and make it excellent. Read `/home/user/briefs/SETUP.md`, `/home/user/quillmark-gallery/AUTHORING.md`, the quill's `design/<name>/brief.md`, its files, and the newest review in `/home/user/reviews/<name>/`.

Fix every Must fix and Should fix finding, and each Polish item unless you can say why not. Where a finding is wrong, say so in your report with the evidence rather than changing the quill to please it. Where the quill belongs to a kit and the fault is in the kit, fix `kits/<kit>/package/`, run `npm run kits`, and re-check every other member of the kit that exists (`npm run check`), since they share it. After fixing, re-render the example, blank and every fixture, LOOK at every page, run `npm run check -- <name>` and, when the page changed on purpose, `npm run references -- --update <name>`. Update the brief where a decision changed. Do not commit.

Report: each finding and what you did about it, anything you disagreed with, kit changes, and the last lines of `npm run check -- <name>`.
