# RVX Integrated Verification Results

## Objective

Validate the interaction of previously verified RVX functional units
through architectural instruction execution and external memory access.

## Experimental Method

The original RVX RTL executes a directed RISC-V program containing
23 encoded instructions.

The testbench provides clock, reset and a synchronous memory model
with configurable response latency.

No hierarchical force is used in the integrated experiment.

## Architectural Signature

| Address | Expected value | Observed value |
|---|---:|---:|
| 0x100 | 7 | 7 |
| 0x104 | 13 | 13 |
| 0x108 | 1 | 1 |
| 0x10C | 7 | 7 |
| 0x110 | 76 | 76 |
| 0x114 | 7 | 7 |

The signature exercises arithmetic instructions, immediate operands,
conditional branches, an unconditional jump and memory writes.

## Memory Latency Evaluation

| Additional wait cycles | Observed cycles | Passed |
|---|---:|---:|
| 0 | 29 | 6/6 |
| 1 | 54 | 6/6 |
| 3 | 104 | 6/6 |
| 7 | 204 | 6/6 |

All four configurations preserved the expected architectural signature.

## Limitations

The experiment evaluates one directed program and four deterministic
memory latency configurations.

Observed cycles include the testbench observation period.
These results are not a general processor performance benchmark.

This experiment does not establish complete ISA compliance or
exhaustive processor-level verification.

## Evidence

- results/analysis/integration/
- results/evidence/rvx_integration_evidence.txt
- results/evidence/rvx_memory_latency_evidence.txt
