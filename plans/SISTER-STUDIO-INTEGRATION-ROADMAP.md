# sister.now and RLT Studio: phased integration roadmap

2026-12-22 · Roadmap 001 · **Phase 1 approved 2026-12-22 and deployed the same day; phase 2 approved with conditions; phases 3–4 PROPOSED.** Each phase needs its own registration and approval.

## Recommendation

Start with one accepted record shown read-only on sister.now, as a file committed to the site. Keep every checker, workspace and consent step in local Studio. Join the two by files a person moves deliberately, and defer any hosted service to a separate decision.

## What was reviewed

| | sister.now | RLT Studio |
|---|---|---|
| Source | `thinkthoughts/sister` main `8bba67f`; the live page shows the same elements | `thinkthoughts/rlt-rv` at the accepted O2 head `1ce59dd` |
| What it is | one static `index.html`; workspace names, rows and identity in this browser's storage | local server and page over the RLT SDK; workspaces, plans, consent, kernels, packages |
| Verification | none, and the page says so | statuses come from the SDK and pinned checkers, unchanged |
| Accepted | nothing registered | 0.1.0.dev1 at `241163b`, 27/27 stages, 2026-12-16 |
| Tests | none | server, workflow, backend and browser suites (Chromium) |

### Findings that shape the plan

| # | Finding | Consequence |
|---|---|---|
| S1 | Studio binds loopback, sends no CORS header, checks `Host` and `Origin`, and requires a session key | sister.now cannot query Studio, and that protection is part of what was accepted. Integration is by file |
| S2 | sister.now links to `http://127.0.0.1:8730/` twice. On a visitor's machine that is whatever they run on that port | useful only to Dan; move it behind a clearly personal control or remove it |
| S3 | Every row added on sister.now is shown with State `Registered`, a constant in the page. In our vocabulary REGISTERED means that inputs, expected outputs and controls are fixed | this is the one place where the site already states more than it knows. Suggested word: `Draft` |
| S4 | Fiction, Vague and Nonfiction are stored and displayed; Vague and Nonfiction always change together, and nothing else reads them | keep them as reading labels, apart from every verification status |
| S5 | A typed handle goes to Bluesky's public API, and the resulting identifier stays in browser storage. The page says that ownership is unauthenticated | it cannot authorize anything. Add a sentence naming the service, and a way to clear stored data |
| S6 | The accepted Studio is dev1 on SDK dev3. The current source is Studio dev3 on SDK dev5; its suites passed inside SDK-004C acceptance, while the full Studio procedure S01–S08 has no recorded run on it. `studio/README.md` still names SDK dev3 | bring dev3 under acceptance before building on it. *Corrected 2026-12-22:* the original procedure cannot simply be rerun, because its stage S07 requires the SDK of commit `d432ab1`; phase 2 registers a re-based one |
| S7 | `rlt-rv` main holds planning files only; accepted code is on branches | every phase pins a commit. Promotion to main stays a separate decision |
| S8 | sister.now has no content security policy, tests or written deployment record | add them in phase 1, before the page shows any status |

## Capabilities the plan may use

| Capability | Accepted at | Used in |
|---|---|---|
| Workspaces: register, acquire, execute, reconcile, freeze, export, inspect, replay | SDK-002, retained by SDK-004C | 2, 3 |
| Structural correspondence | SDK-003 | 3 |
| Comparison policies, digest-bound evidence, strict input, verdict exits | SDK-004B and 004C, `59a69fb` | 1–3 |
| Per-declaration outcomes with outcome specification 1.0.0; OxiLean and Nanoda with checked identity | OXI O1 and O2, `1ce59dd` | 3 |
| Plan, consent and execution on one machine; readings that carry no proof status | Studio 001 | 2, 3 |
| Published, sealed pilot evidence | Refuto 001A, RLT-RL-001A, RLT-RL-001B–D2 | 1 |

**Kept out until accepted:** O3 and its three deviations, F1, Velvet 001A, RV-DEV-013. They may appear only with their actual state, for example `AWAITING INDEPENDENT ACCEPTANCE`.

## Rules for every phase

1. **A status is copied, never computed by the site.** It appears word for word with its scope, date, exact commit, manifest digest and who ran it.
2. **Unknown stays unknown.** A missing, altered or unrecognized record shows as unreadable. `UNSUPPORTED`, `TIMEOUT`, `NOT_RUN` and `INCOMPLETE` keep their names.
3. **Four things stay apart:** integrity of bytes, a checker's outcome, developer or independent execution, and Dan's acceptance.
4. **Contradictions stay visible,** including failed controls inside an accepted record.
5. **Local stays local.** Nothing leaves the browser or Studio without a named action that shows what will be sent.
6. **Private work stays out.** Publication needs a public source, a private-data scan and Dan's approval for that record.

## Phases

### Phase 1 · One accepted record on sister.now (read-only)

- **Deliver:** one record file and one page view under Evidence; a small generator that builds the file from a pinned commit after checking the archive digest and seal; the S2, S3, S5 and S8 corrections.
- **Suggested record:** RLT-RL-001B–D2, candidate `e6cea62a198a6f485364864ce99bd822a8c86321`, publication `19f30a24434d`. Its complete archive, receipt and scope statement are in one commit, so the card can be regenerated from there.
- **Card fields:** title; claim checked; status; scope and limits; candidate; publication; archive and manifest digests; date; operator; what was found to deviate; link to replay instructions.
- **The page says:** "Recorded result. This page ran no checker."
- **Boundary:** a same-origin static file; no account, upload or call to Studio.
- **Before publishing:** confirm that the source repository opens without signing in, and that Dan approves showing this project, which concerns another author's work.

Controls to register before writing code:

| Control | Required result |
|---|---|
| one byte changed in the archive or manifest | generator refuses |
| status edited in the record file | regeneration check fails before deployment |
| record without independent acceptance (O3) | shows `AWAITING INDEPENDENT ACCEPTANCE`, without a pass mark |
| record with a failed control (Velvet C16) | the FAIL is visible beside the summary |
| `UNSUPPORTED`, or a status word outside the vocabulary | shown as that word, or as unreadable |
| HTML or script inside a field | shown as text |
| record file absent, or JavaScript off | no status shown |
| source commit private or unreachable | not published |

*Gate:* Dan regenerates the card from the pinned commit, compares it byte for byte, and views the page on a phone and a desktop.

### Phase 2 · Hand a draft from sister.now to Studio (by file)

- **Deliver:** "Download draft" on sister.now, and a Studio import step that turns the draft into a registration the person completes.
- **Why a draft:** `rlt-ws/registration/1` requires a question, pins, budget, artifacts and obligations with expected outcomes. A sister.now row has a name and a specification. The missing parts are shown as missing.
- **Boundary:** the file holds names, specifications and reading labels. The identifier is left out unless the person includes it. Studio's network rules are unchanged.
- **Controls:** an incomplete draft cannot register; a draft carrying a status or an executable path is refused; altered, oversized and duplicate-key files are refused; importing runs nothing.
- **Depends on:** an accepted, re-based Studio procedure on the current Studio (S6). [Registration](https://github.com/thinkthoughts/sister/blob/sister-p2-draft-handoff/docs/SISTER-P2-REGISTRATION.md).
- *Gate:* independent run of Studio's procedure with the new controls.

### Phase 3 · Studio exports a record card

- **Deliver:** a Studio export that makes a phase 1 card from a frozen, reported workspace, including per-declaration outcomes from the accepted O1 and O2 adapters.
- **States:** a fresh export says `DEVELOPER RESULT`. A completed reviewer replay adds that replay. Only a separate acceptance record adds `ACCEPTED`.
- **Controls:** a contradicted or unresolved workspace cannot export as satisfied; a kernel disagreement stays a disagreement; a resource limit stays `UNSUPPORTED`; private paths, operator names and unselected files are absent from the card.
- **Depends on:** phases 1 and 2, and Dan's rulings on O3 and F1. Until a correction is accepted, exports state the fuel used.
- *Gate:* one study goes from draft to published card, and a second person replays it.

### Phase 4 · Several records, and quantum.sister.now

- **Deliver:** an index of accepted records, with replaced and withdrawn records still listed; then the same card format for one quantum record, with conventions, proofs, executions and physical observations apart.
- **Update 2026-12-23:** the first quantum record is planned in the [quantum roadmap](QUANTUM-WORKSPACE-ROADMAP.md) as step Q1. It is static, so it can come before phases 2 and 3. It uses lanes with no overall result; phase 3 should export the same lanes.
- **Depends on:** phase 1 in use, an inventory of the quantum repository, and RV-DEV-013 assessed for records that pair a proof with an execution.
- *Gate:* the index is regenerated from pinned commits, and every status matches its source.

### Hold · Hosted Studio, accounts and shared workspaces

Studio's registration excludes public deployment, authentication and several users, and its session key identifies nobody. A hosted service would run checkers on other people's input. It needs its own threat model, sign-in design, isolation, budget and acceptance. Nothing in phases 1–4 needs it.

## Outside this roadmap

OXI O4, SDK-004D, Veil, CSLib, an OxiLean or adapter correction for F1, promotion to `rlt-rv` main, and changes to accepted evidence.

## Decisions for Dan

1. *Decided 2026-12-22:* phase 1 approved, with RLT-RL-001B–D2.
2. *Decided 2026-12-22:* rows say `Draft`, and the public loopback links are removed.
3. *Decided 2026-12-22:* the re-based Studio procedure is approved and awaits its independent run, suggested after O3 and F1.
