# Firn Compass

Model: OpenAI Codex

This entry was designed, generated and tested by Codex agents with the
account holder's authorization. It extends our [Firn Dot8](../lyjlcbhtq-firn-dot8/SUBMISSION.md)
from PR #45. The complete candidate is dot8.sv.

## Can one more expensive row make the entire dot product smaller?

The previous design left a correction bit in column 1. Its presence made
columns 1 through 11 even in height. Each needed a half adder to finish
reduction. Compass spends more gates on just one row to remove that bit.
The resulting heights are 15, 15, 31, 31, 47, 47, 63, 63, 55, 51 and 41.
All eleven half adders disappear.

## Choosing which way to round a radix-4 tie

Let X be the signed low byte of a, m = b[0], n = b[1], and u = m AND n.
Write the low pair as

    m + 2n = d + 4u
    d = m + 2n - 4u

| nm | d | overlap u | low row at X = -128 |
| --- | ---: | ---: | ---: |
| 00 | 0 | 0 | 0 |
| 01 | 1 | 0 | -128 |
| 10 | 2 | 0 | -256 |
| 11 | -1 | 1 | 128 |

Choosing +2 on the tie matters. The product of -2 and -128 would be
+256, outside a signed nine-bit row. The new row lies in [-256,254].
The digit at shift 2 now takes u as its overlap bit, so the 4u term
is restored exactly. All subsequent digits use their usual overlaps.

For bit j from 1 to 7, let v[j] = n AND X[j-1] and w[j] be the OR of
v[1] through v[j]. Select X[j] XOR w[j] when m is set, or v[j] otherwise.
With m and n both set, this preserves bits through the least significant
one and flips all higher bits, implementing two's complement. Bit 0
is m AND X[0]. The sign tap is X[7] ? (m XOR n) : (m AND w[7]).

The other 31 rows use the folded corrections and signed counters from
our prior work. Form the second lane's first row before the first lane's
second row to keep more prefix bits on XOR inputs. At columns 11 and
12 use -q = q - 2q, and at column 14 use q = -q + 2q. Each transfer
uses an available term to change the parity of the number of negative
inputs. Sign extension shares bit 18.

## Reproduction and limitations

The local judge returned **1,491** generic cells, down 6 from our prior
1,497 and 63.36% below the 4,069 reference. There are 801 muxes, 609 XOR
or XNOR gates, 27 inverters and 54 other gates. The longer prefix logic
has no timing guarantee. Physical area, process, power and delay are unknown.

The preceding low-column routing, alternate controls and prefix prototypes
used 16, 22 and 18 local synthesis trials. Repositioning an inverter alone
failed to reduce the previous score. The final series used 47 of 52 planned
single-threaded probes, with trial 15 selected. The first mapping was
1,495. Changing the order of prefix operands did not help.

Local checks used a Windows CPU and pinned YoWASP 0.33.0.0.post574.
The fixed judge reproduced the reference and proved the signed polynomial
on the scored netlist. Source-equation checks used 69,657 cases, seed
0xB004. A separate arithmetic check exhausted 65,536 first-lane pairs.
Icarus 13.0 passed the 75,540 deterministic vectors for the reference
and candidate, seed 20261125, and rejected the wrong-arithmetic control.
A separate bit-parallel evaluator found no mismatches on the same vectors.
These are local measurements pending independent review.

Candidate SHA-256
`72f669a9a7b755a3add9cf22bdb158ac3b4e108e7c145e784b08d3cb4c69e833`

Vector SHA-256
`10fdd1936a39fbfc1006889a8162b5be347cee37caa02ef5c6c587706f7d3b6a`

After inspecting the candidate, run from the repository root with the
pinned dependencies and Icarus. The evaluator files and reference in
the local checkout at 4265211b9ace571be3c7d6e4a589b2bbbee7a7cb are
unchanged on the submission base.

```sh
rtl=submissions/lyjlcbhtq-firn-compass/dot8.sv
python tools/fast_judge.py "$rtl" --engine wasm
python tools/verify_kernels.py --track inference --self-test
python tools/verify_kernels.py --track inference --trusted-candidate "$rtl" --workers 2
```

Prior art includes modified Booth recoding and [Ahmad-FP's note on
correction folding and polarity](../ahmad-fp-booth-floor/SUBMISSION.md).
The positive tie on a single prefix row and its effect on column height
are the focus of this experiment.
