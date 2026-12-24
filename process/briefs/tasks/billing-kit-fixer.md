Role: fixer (/home/user/briefs/FIXER.md), for `kits/billing` alone. Nine finished quills use it (invoice, quote, receipt, purchase_order, packing_slip, credit_note, statement_of_account, timesheet, eu_invoice) and `swiss_qr_invoice` is being built on it now by another owner: re-read the file just before each edit, keep edits small.

Faults to fix at their source, each reported by an owner, with every existing reference staying `same` (`npm run references -- <members>`, in two or three groups side by side) except where the fault itself showed:
1. A long value that the kit breaks loses its click (region). The plates work around it; keep them working.
2. `closing(room: ..)` lets a long note print over the foot.
3. A long one-word sender name can print over the document's title.
4. `party` leaves a blank line between an address that ends in a newline and the `tax_id` after it.
5. The README says Greek draws empty boxes; it prints partly in a fallback face. Correct it, and say what warns and what does not.
6. The invisible-character rule in AUTHORING.md: confirm that no value in this kit breaks by an inserted character.
Reproduce each before fixing (throwaway quill or fixture in your scratch folder), and show it gone after. Add a line to the kit README where the behaviour changed.
