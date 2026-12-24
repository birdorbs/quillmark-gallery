---
area: cli
severity: papercut
quill: direct_deposit_form
title: Grouped warnings name only the first row they occur at
---
A document with the same mistake in two account rows prints:

```
warning: This routing number fails its check digit. Copy it again from the bottom of a check, or ask your bank. (typst::plate_warning)
  at main.accounts[0].routing
  2 times; --json lists each
```

The second occurrence is at `main.accounts[2].routing`, which matters as much as the first, and the text output hides it. When the same message comes from different paths, listing each path (`at main.accounts[0].routing, main.accounts[2].routing`) would cost one line and save a second run with `--json`. Grouping identical message-and-path pairs (the same warning emitted twice from one place) is the case where "2 times" alone is right.
