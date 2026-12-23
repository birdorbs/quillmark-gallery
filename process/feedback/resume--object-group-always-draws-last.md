---
area: editor
severity: friction
quill: resume
title: A top-level object cannot be drawn before the ungrouped fields, so the writer's name comes last in the form
---
JSON Resume's shape is one object, `basics`, beside eleven top-level arrays (`work`, `education`, …). A writer starts with their name, so `basics` should open the form. Declaring it first draws `quill::field_after_object` on every array ("declared after the object 'basics', but draws above every panel"), which fails `check --strict`, and the editor draws the arrays above the panel whatever the order. The only ways to put the name first are to flatten `basics` or to wrap the arrays in an object, and either breaks the mapping to JSON Resume that is the point of the schema.

I expected declaration order to be the drawing order, or a `ui` hint to say "this group first". I declared `basics` last and accepted "About you" at the foot of the form, under twelve other fields. A `ui: { order: first }` on an object, or simply honouring declaration order for objects among arrays, would have fixed it.
