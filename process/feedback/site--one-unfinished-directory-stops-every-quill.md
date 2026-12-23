---
area: cli
severity: friction
quill: site
title: A version directory with no Quill.yaml yet stops build and fromDir for every quill
---
While another quill was being written, `quills/invoice/0.1.0/` existed with no `Quill.yaml` in it. From then, `quillmark build --config app.yaml --out dist/app` failed with `Quill "invoice@0.1.0" is missing required "Quill.yaml"`, and so did `fromDir(root)` in `@quillmark/quiver/node`, which `scripts/example.mjs` uses to read any quill's example markdown. Two finished quills could not be built or read because a third was half-made. `render`, `pack` and `schema` on a quill's own directory were unaffected.

I expected a directory that is not yet a quill to be skipped with a warning, or a way to name the quills to build.

Instead `scripts/site.mjs` copies each quill that renders into `.cache/site/` and builds the app, and reads each example, from those copies.

`quillmark build` taking several quill names, or a `--skip-broken` that reports what it left out, would remove the staging.
