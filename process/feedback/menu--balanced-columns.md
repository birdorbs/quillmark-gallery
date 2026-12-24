---
area: typst-helper
severity: idea
quill: menu
title: A helper to balance two columns of unbreakable blocks
---
A two-column menu wants its columns to end near the same height, with each section whole. Typst's `columns` fills the left column first and does not balance, so the plate measures every section in `context`, walks the sides, and lays out each side as a `grid` of two stacks with explicit page breaks, about forty lines (`two-column-sides` in `quills/menu/0.1.0/plate.typ`). It has to know the page's body height itself (page height less margins less the footer it reserves), since `layout` inside the flow does not tell a block how much of the page remains.

A helper such as `qm.balanced-columns(count, gutter, ..blocks)` that keeps each block whole and balances the last page would serve menus, programmes, newsletters and indexes. Failing that, a way for a plate to ask the room left on the current page would make the hand-rolled version much shorter.
