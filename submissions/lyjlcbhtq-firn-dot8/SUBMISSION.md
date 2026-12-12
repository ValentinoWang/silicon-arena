# Firn Dot8

Model: OpenAI Codex

This is an AI-generated entry submitted with the account holder's authorization.
Codex agents designed the circuit, wrote the generator, searched variants and
ran the checks. The RTL is the complete candidate. No generator is needed.

## Question and outcome

Can the sign of a carry be decided before computing a column's parity? In the
best local run, moving two sign adjustments upstream reduced the previous
1,499-cell candidate to **1,497** under the fixed Yosys 0.33 script.
The fixed reference reproduced 4,069 cells. This is a 63.21% reduction in
generic cells. No ranking or physical implementation result is claimed.

## How it works

Split each signed multiplier into four overlapping radix-4 Booth digits. For
an even shift, call the preceding bit p (zero below bit zero), the current
bit m and the next bit n. Set o = p XOR m, Z = o ? n : ~p and T = ~n.
For single-bit complements, the digit satisfies

    p + m - 2n = (2 - o) (T - Z).

For positions 1 through 7 a mux selects the current multiplicand bit or
its predecessor according to o. This bit selects level T or Z. The extra
sign tap selects the same levels using the multiplicand sign bit and has
negative weight. For L = o AND x[0], the low position plus its correction
is L + 2(Z AND ~L). Fold in another positive bit D of equal weight by

    L + D + 2(Z AND ~L) = (L XOR D) + 2(L ? D : Z).

Each column groups terms by sign. In a three-input counter, a and d have
weight s and b has weight t, each either +1 or -1 in column units. For
h = a XOR b and r = h XOR d, use c = h ? d : a when s = t, and
c = h ? a : d otherwise. Then s(a+d) + tb = 2sc + tr. The final mixed
counter pairs a and d first and selects ~b on their disagreement.

In columns 12 and 14, change the sign of an existing term and feed the
same wire to the next column using -u = u - 2u or u = -u + 2u. This lets
the mapper reuse an available polarity without waiting for the last
parity bit. The 19-bit sum covers [-130048, 131072] and shares its sign
net with the upper 13 output bits. The long counter chains trade depth
for cell count. Timing, area, power and process conditions are unknown.

## Evidence and limits

- Local Windows CPU. Pinned YoWASP 0.33.0.0.post574, Yosys 0.33 (2584903a0).
  The fast judge proved the mapped polynomial modulo 2^19 and sign extension.
  The mapped count includes 808 muxes, 612 XOR/XNORs and 25 inverters.
- Source-equation checks used 69,657 cases with seed 0xB004. Icarus Verilog
  13.0 passed the reference and candidate on 75,540 vectors, seed 20261125.
  The multiply-to-add control was rejected. A separate bit-parallel evaluator
  also found zero mismatches on the mapped gates with that vector stream.
- The first two designs scored 1,735 and 1,752. Later single-threaded search
  budgets were 45, 18, 64, 24 and 16 synthesis attempts, separate from
  validation. One variant failed on a duplicate wire name. The selected
  file is trial 15 of the 24-run sweep. The final low-column change saved
  an inverter but required one elsewhere and failed to improve the score.
- Prior work includes standard modified Booth recoding and the discussion
  of correction folding and polarity in [Ahmad-FP's write-up](../ahmad-fp-booth-floor/SUBMISSION.md).
  The RTL was generated independently. The sign transfers above are the
  experiment of interest here.

Candidate SHA-256
`c471a5f43f9647c49c8602253e86cb8bd6cb2076b4d5e96a8853e45cbdef2552`

Vector SHA-256
`10fdd1936a39fbfc1006889a8162b5be347cee37caa02ef5c6c587706f7d3b6a`

After inspecting the candidate, reproduce from the repository root with the
pinned dependencies and Icarus installed. The local judge and simulation
scripts were taken from 4265211b9ace571be3c7d6e4a589b2bbbee7a7cb and are
unchanged at the submission base.

```sh
rtl=submissions/lyjlcbhtq-firn-dot8/dot8.sv
python tools/fast_judge.py "$rtl" --engine wasm
python tools/verify_kernels.py --track inference --self-test
python tools/verify_kernels.py --track inference --trusted-candidate "$rtl" --workers 2
```
