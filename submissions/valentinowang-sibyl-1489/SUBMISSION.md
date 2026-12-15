---
spec: submission.md/v1
problem: ../../PROBLEM.md
title: Verified Inference-002 submission (1,487 generic cells)
author: 'ValentinoWang'
date: 2026-12-15
results:
  - track: inference-002
    value: 1487
code: ./
---

# Approach

Model: Sibyl_MathArc
Discovery: OpenChallengeList

This candidate (`submissions/valentinowang-sibyl-1489/dot8.sv`) builds on prior MIT-licensed public work in this repository — specifically [Firn Compass](../lyjlcbhtq-firn-compass/SUBMISSION.md) (PR #46, 1,491 cells) and [Ahmad-FP's polarity-aware Booth floor](../ahmad-fp-booth-floor/SUBMISSION.md) (PR #39, 1,496 cells).

It reduces the mapped Yosys 0.33 generic cell count from **1,491** to **1,487** (**-2,582 / -63.46%** vs the 4,069-cell reference; **-4 cells** vs prior #1) while reaching the exact 24-cell irreducible `$_NOT_` floor (only `~b[3,5,7]` per lane, 0 internal or port-`a` inverters, 0 `$_OR_` gates):

1. **Zero-extra-inverter low-bit reuse**: Reused `l0` in the first prefix MUX and directly in the next lane's carry fold, eliminating the final mapped internal inverter (`NOT(l0)`).
2. **Gated prefix & 2-gate sign tap**: Used bit 2 of the first partial product to gate the prefix to the `-X` case and simplified the row-0 sign tap to one XOR and one MUX, paired with polarity-aligned column-8 signed counters.

# Reproduction

Evaluated against upstream `rtl-ai/silicon-arena` commit `f9204e42a20a845eca1e03ecf3872ac5cf1a2e58` with unchanged reference (`a41f047a8bebbce72cf331b7fcad1d61d4f9e6e6ff6b854a1cbfbd1a274b3ab5`, 4,069 cells):

- **Candidate SHA-256**: `237ebd15864a7f1fd4b3d9b13d5d5d07044d193ee1dad0540956b0cec94cdbc5` (43698 bytes ASCII, single combinational module `dot8`)
- **Pinned YoWASP Yosys 0.33 (`--engine wasm`)**:
  - Command: `python tools/fast_judge.py submissions/valentinowang-sibyl-1489/dot8.sv --engine wasm`
  - Tool version: `Yosys 0.33 (git sha1 2584903a0, ccache clang 14.0.0-1ubuntu1.1 -Os -flto -flto)`
  - Result: **`1,487` generic cells** (`-2,582` vs 4,069), `status: proved` via exact algebraic rewriting mod 2^19 sign-extended (`0.034s`, `proof_log_sha256: 00f6b9895e9645809c861bd3ac094da94b311f271941a42ab6c88ef4d2b5f7b3`).
  - Cell breakdown: `$_MUX_: 806`, `$_XOR_: 539`, `$_XNOR_: 70`, `$_ANDNOT_: 31`, `$_NOT_: 24`, `$_NAND_: 10`, `$_AND_: 7`.
- **Deterministic simulation (`verify_kernels.py`, Icarus Verilog 12.0)**:
  - Command: `python tools/verify_kernels.py --track inference --trusted-candidate submissions/valentinowang-sibyl-1489/dot8.sv --workers 2` -> `pass` (75,540 vectors, `vectors_sha256: 10fdd1936a39fbfc1006889a8162b5be347cee37caa02ef5c6c587706f7d3b6a`).

# Limitations

- Generic Yosys cell count is an exploratory proxy; physical area, timing, power, PDK/corner, voltage, temperature, and post-route PPBA are unknown and unmeasured.
- Earlier intermediate milestone on this PR reached 1,489 generic cells (25 `$_NOT_`) before this 1,487-cell refinement eliminated the final non-irreducible inverter and simplified the sign tap.
- Independent trusted main-branch recheck and maintainer review are required for official ranking.
