# RLT-QEC-002 supplement 001: a second enumerator

2026-12-24. **Supplementary review evidence. It changes no verdict.** Dan asked for it to be kept, with its provenance and exact digests.

| Claim in QEC-002 | Level, before and after |
|---|---|
| each of the 46 listed masks is a cycle | V |
| the list is complete up to weight 7 | **R** |
| d_X ≤ 10 | V |
| d_X ≥ 8, and 8 ≤ d_X ≤ 10 | **R** |

O-1 to O-8 stay open. The accepted folders `qec-002a` and `qec-002b` are untouched.

## What it is

- `exhaustive.c` tries every set of up to 7 of the 90 qubits, 8,140,616,224 in all, with no splitting, symmetry or pruning.
- `check.py` compares that with a second search of its own, with `Z7.txt`, `W.txt` and `ranks.json`, and recomputes both ranks and k. It imports nothing from RLT.
- `negatives.sh` confirms that five altered inputs are rejected.

Result: the same 46 cycles; ranks 41 and 41; k = 8; the weight-10 cycle lies outside the boundaries.

## Provenance

| | |
|---|---|
| Origin | [QSN-001 review](https://github.com/thinkthoughts/quantum/blob/86c651c89b1ed51b85685be79fd5cad21de708e3/reviews/QSN-001/REVIEW.md), `thinkthoughts/quantum` at `86c651c89b1ed51b85685be79fd5cad21de708e3`. The seven files here are byte-identical copies |
| Author | Claude, in the session that reviewed QSN-001, on 2026-12-24 |
| Relation to 002a | written separately, by another method. **Claude also wrote 002a's enumerator,** and this author had read 002a's document and seen its result first |
| Checked against | RLT `6514e29a59e2805b7feded176763318afe05b1d5` |
| Review of these programs | **none** |

## What it can and cannot carry

It is a program's run, so it belongs to computational execution. Without a review of the programs it supports completeness by agreement only. 002a, section 3, lists an independently authored enumerator as open. **That item stays open here:** whether this one meets it is for a later review of QEC-002.

**The search stops at weight 7 on purpose.** Weights 8 to 10, and so the exact value of d_X, belong to RLT-QEC-002c.

## Run

```sh
cd research/qec-002-supplement-001 && sha256sum -c MANIFEST.sha256
gcc -O3 -march=native -o /tmp/exhaustive programs/exhaustive.c
/tmp/exhaustive 7 0 1 > /tmp/found.txt 2> /tmp/counts.txt
python3 -I programs/check.py .. /tmp/found.txt /tmp/counts.txt      # INDEPENDENT_CHECK=PASS
bash programs/negatives.sh .. /tmp/found.txt /tmp/counts.txt        # NEGATIVES=PASS
```

"Independent" in the program's output means independent of RLT's code.

## SHA-256

```
b3fb5f3b17c2a4bfd0fd16f6160e79299db9e5d9bf828b5d10a27273f20424f0  programs/check.py
8a4e66742c872bcf3dd435a99372d4646f937443278914ab3d0546d9adfc0f15  programs/exhaustive.c
ceb8e6bc5280a52e09911c60f0c51fb2843682c5d16748e9df988614775799cf  programs/negatives.sh
918345d9a4a75176943d7b4f6c4915f53641d463b28d29c0770fa4e0502eca35  results/counts.txt
0ff1ea69f17ca68898d714fca04ea6e2ee9e49b12fcde2ddd94f7165d82a0f7e  results/exhaustive.txt
25cc4fcd4731e6f8b875a6f9727e8d1b140c442dd32c0cabe1cea70c11cf6e9d  results/independent.txt
111ab482c2e58d998ae04b6ccb1e7eaac8ccd3fd4ef7976f0d9ab361851bee8e  results/negatives.txt
```
