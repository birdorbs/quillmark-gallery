~~~
$quill: status_report@0.1
$kind: main
title: Warehouse move
health: done
previous_health: at_risk
summary: The last pallet left Dock Street on Thursday. This is the final report.
period_start: 2026-11-30
period_end: 2026-12-11
issued: 2026-12-14
workstreams:
  - { name: Racking, health: done, owner: Bram de Wit }
  - { name: Stock transfer, health: done, note: "14,310 pallets, 22 of them damaged", owner: Bram de Wit }
  - { name: Dock Street handback, health: on_track, note: Final inspection with the landlord on December 18, owner: Yusra Haddad }
highlights:
  - Moved the last 1,940 pallets
  - Reached full dispatch speed at the new site on December 8
authors:
  - { name: Yusra Haddad, role: Operations manager, email: yusra.haddad@tollerton.example }
prepared_for: The board of Tollerton Supply
paper: a4
milestones:
  - name: Racking
    baseline: 2026-11-20
    forecast: 2026-11-20
    happened: true
  - name: Stock transfer
    baseline: 2026-12-04
    forecast: 2026-12-10
    happened: true
  - name: Dock Street handback
    baseline: 2026-12-18
    forecast: 2026-12-18
budget:
  - item: Removals contract
    budget: 48000
    spent: 51250
    forecast: 51250
currency: EUR
~~~
