# RLT-OPS-001: acceptance record, steps S1 and S2

**ACCEPTED by Dan Hawkley, 2026-12-23**, on his independent runs. The rule was: S1 and S2 are accepted when parts A, B and C pass and Dan records it.

| Part | Reported by Dan | Candidate the instructions named |
|---|---|---|
| A · tools | PASS | `c958a290097701212d11ae6b9fef37f9eb681a57` |
| B · backends | PASS; all five accepted backends protected and verified | the same |
| C · post-quantum packing, disk copy, restore | PASS | `e45c1a17e841bd319ea08f0ed958f280453c3d43` |
| C · restricted Backblaze key, `STORE_CHECK` | PASS; the original key is still in use | `600ea3706c212b89dfc29655c4f07111aaf5c6f1` |
| C · object copy, with correction B2-F1 | PASS | `1eef57f7b24b4377cd7a6959777afc24a060da52` |
| **RLT-BH-001**, the three Paper 7 archives | **ARCHIVED**, nothing missing | |

## What this record rests on

- Dan's statements. His reports did not name the commits; the table shows what he was asked to run. The developer has not seen the output, the receipt or the archive.
- The public receipt from `archive.py public` is not in Git yet. The design asks for it; this is the one open paper item.

## What follows

- The server copy of RLT-BH-001 stays 30 days after its ARCHIVED date, so until 2027-01-22 at the earliest. The receipt has the exact time. Removing it later needs Dan's approval of a plan.
- One item is archived. All other evidence on the server is still unarchived and protected.
- The restricted key was set to end after 90 days, around 2027-03-23. `STORE_CHECK` is good for 90 days as well.
- The object lock ends after one year. Renewal is not built.
- **Automated deletion remains unauthorized** (Dan, 2026-12-23). The backends' originals stay.
