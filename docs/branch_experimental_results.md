# Branch Decision Logic Verification

## Objective

Evaluate verification stimulus strategies and fault propagation in
the RVX branch decision logic using SystemVerilog and UVM.

## Verification Requirements

| ID | Requirement |
|---|---|
| BR-01 | BEQ equality comparison |
| BR-02 | BNE inequality comparison |
| BR-03 | BLT signed comparison |
| BR-04 | BGE signed comparison |
| BR-05 | BLTU unsigned comparison |
| BR-06 | BGEU unsigned comparison |
| BR-07 | Unconditional jumps |
| BR-08 | Illegal and non-branch instruction behavior |

## Functional Results

- RTL directed tests: 31/31 passed.
- UVM directed tests: 67/67 passed.
- Defined directed functional coverage: 100%.
- Randomized and hybrid regression: 9000/9000 passed.

| Strategy | Mean Coverage | Standard Deviation | Mean CPU Time |
|---|---:|---:|---:|
| Uniform | 52.72% | 14.67 | 0.343 s |
| Balanced | 100.00% | 0.00 | 0.403 s |
| Hybrid | 100.00% | 0.00 | 0.407 s |

Each strategy used 1000 vectors and three seeds: 7, 42 and 123.
The hybrid strategy included 67 directed and 933 random vectors.

## Fault Sensitivity

Single-bit inversions were applied independently to RS1
for each conditional branch instruction, with both original
operands equal to zero.

| Instruction | Injected | Detected |
|---|---:|---:|
| BEQ | 32 | 32 |
| BNE | 32 | 32 |
| BLT | 32 | 1 |
| BGE | 32 | 1 |
| BLTU | 32 | 0 |
| BGEU | 32 | 0 |
| Total | 192 | 66 |

All 192 runs were classified as valid by the analysis script.
Observed results agreed with the mathematical predictions.

## Limitations

The results depend on the selected operand values, observation
points and single-bit fault model.

No observable change does not establish hardware fault tolerance.

The environment stimulates internal signals in the original RVX RTL.
It does not execute complete architectural instruction sequences.

Functional coverage refers to the defined coverage bins only.

## Evidence

- results/analysis/branch/
- results/evidence/branch_verification_evidence.txt
- results/evidence/branch_fault_evidence.txt
- results/evidence/branch_coverage_evidence.txt
