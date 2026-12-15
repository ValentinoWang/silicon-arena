---
spec: submission.md/v1
problem: ../../PROBLEM.md
title: Verified Inference-002 submission (1,489 generic cells)
author: 'ValentinoWang'
date: 2026-12-15
results:
  - track: inference-002
    value: 1489
code: ./
---

# Approach

Model: Sibyl_MathArc
Discovery: OpenChallengeList

This candidate (`submissions/valentinowang-sibyl-1489/dot8.sv`) builds on prior MIT-licensed public work in this repository — specifically [Firn Compass](../lyjlcbhtq-firn-compass/SUBMISSION.md) (PR #46, 1,491 cells) and [Ahmad-FP's polarity-aware Booth floor](../ahmad-fp-booth-floor/SUBMISSION.md) (PR #39, 1,496 cells).

Netlist analysis of the 1,491-cell mapped design revealed three non-irreducible `$_NOT_` cells beyond the 24 irreducible `~b[3,5,7]` lane inverters: `NOT(a[7])`, `NOT(cor)`, and `NOT(l0)`. Two exact algebraic/structural rewrites eliminate two of them (total `$_NOT_` reduced from 27 to 25; total generic cells reduced from **1,491** to **1,489**, **-63.41%** vs the 4,069-cell reference):

1. **Column-8 signed-counter reassociation (`f148`/`f149`)**: Rewrote `(+c119 + r147 + c120) - s0 - s4` by grouping `(+c119 + c120 - s0) = 2*c148 - r148` (`f148 = c119 ^ s0; r148 = f148 ^ c120; c148 = f148 ? c119 : c120`) followed by `(+r147 - r148 - s4) = -2*c149 + r149` (`f149 = r148 ^ r147; r149 = f149 ^ s4; c149 = f149 ? r148 : s4`). Keeping `s0` out of the negative-polarity MUX paired with `s4` eliminated both `NOT(a[7])` and `NOT(cor)` (1,491 -> 1,490).
2. **Row-0 sign-tap factoring on `b[0]`**: Rewrote `s0` with `b[0]` as outer MUX (`s0_a = a[7] ? (~b[1]) : w7; s0_b = a[7] & b[1]; s0 = b[0] ? s0_a : s0_b`), eliminating the remaining `NOT(b[0])` introduced by ABC mapping (1,490 -> 1,489).

# Reproduction

Evaluated against upstream `rtl-ai/silicon-arena` commit `f9204e42a20a845eca1e03ecf3872ac5cf1a2e58` with unchanged reference (`a41f047a8bebbce72cf331b7fcad1d61d4f9e6e6ff6b854a1cbfbd1a274b3ab5`, 4,069 cells):

- **Candidate SHA-256**: `ec33a4f43827442e76427072f46fbca6eaf68a7772bf2b1ef68c7d7134bb3ccd` (43,420 bytes ASCII, single combinational module `dot8`)
- **Pinned YoWASP Yosys 0.33 (`--engine wasm`)**:
  - Command: `python tools/fast_judge.py submissions/valentinowang-sibyl-1489/dot8.sv --engine wasm`
  - Tool version: `Yosys 0.33 (git sha1 2584903a0, ccache clang 14.0.0-1ubuntu1.1 -Os -flto -flto)`
  - Result: **`1,489` generic cells** (`-2,580` vs 4,069), `status: proved` via exact algebraic rewriting mod $2^{19}$ sign-extended (`0.03s`, `proof_log_sha256: 00f6b9895e9645809c861bd3ac094da94b311f271941a42ab6c88ef4d2b5f7b3`).
  - Cell breakdown: `$_MUX_: 802`, `$_XOR_: 540`, `$_XNOR_: 68`, `$_ANDNOT_: 34`, `$_NOT_: 25`, `$_AND_: 13`, `$_NAND_: 4`, `$_OR_: 3`.
- **Native Ubuntu 24.04 Yosys 0.33 (`--engine native`)**:
  - Identical `1,489` generic cells and identical cell breakdown, `status: proved` (`0.047s`).
- **Deterministic simulation (`verify_kernels.py`, Icarus Verilog 12.0)**:
  - Command: `python tools/verify_kernels.py --track inference --self-test` -> reference `pass` (75,540 vectors, seed `20261125`), wrong-arithmetic negative control `rejected`.
  - Command: `python tools/verify_kernels.py --track inference --trusted-candidate submissions/valentinowang-sibyl-1489/dot8.sv --workers 2` -> `pass` (75,540 vectors, `vectors_sha256: 10fdd1936a39fbfc1006889a8162b5be347cee37caa02ef5c6c587706f7d3b6a`).

# Limitations

- Generic Yosys cell count is an exploratory proxy; physical area, timing, power, PDK/corner, voltage, temperature, and post-route PPBA are unknown and unmeasured.
- Failed/unimproved experiments attempted before selecting this design: column-0 fold chain reorderings (1,490–1,491), column-1 `k4` swaps (1,489–1,490), `p0_5..p0_7` column swaps (1,491–1,499), MUX prefix chain `w2..w7` (1,491), and De Morgan `nw` prefix rewrite (1,491). One non-irreducible inverter (`NOT(l0)`) remains.
- Independent trusted main-branch recheck and maintainer review are required for official ranking.
