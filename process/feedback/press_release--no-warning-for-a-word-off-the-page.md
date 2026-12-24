---
area: engine
severity: idea
quill: press_release
title: A plate has no simple way to break or warn on a word wider than its line
---
A 52-letter compound in the headline at 26 pt runs off the right edge of the sheet with no diagnostic. The kit turns hyphenation off, as display type should be, so nothing breaks it. Every plate with large type has to measure each word itself to notice, which none here does; `max` counts characters in the whole value.

What would help: a render warning naming the field when text claimed by a region crosses the page edge. The regions already know the field and the box. (design_doc reports the same silence for wide text in a body.)
