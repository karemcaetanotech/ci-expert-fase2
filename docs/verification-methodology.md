# Verification and Fault Injection Methodology

## 1. Research Objective

Develop a coverage-driven UVM verification methodology
for the 32-bit ALU derived from the RVX RISC-V processor.

## 2. Device Under Test

The DUT is an isolated ALU wrapper reproducing
arithmetic and logical operations extracted from
the original RVX RTL.

## 3. Verification Architecture

The SystemVerilog UVM environment includes:

- Transaction
- Directed sequence
- Constrained-random sequence
- Sequencer
- Driver
- Monitor
- Scoreboard
- Functional coverage subscriber
- Agent
- Environment
- Testbench

## 4. Directed Verification

The directed sequence contains 22 test vectors,
including arithmetic, logical, shift and boundary
condition tests.

The final fault-free validation produced:

- Total: 22
- Passed: 22
- Failed: 0
- Functional coverage: 100%
- UVM warnings: 0
- UVM errors: 0
- UVM fatal errors: 0

## 5. Constrained-Random Verification

Random stimulus generation was evaluated using
1000, 10000 and 100000 test vectors.

The random seed was fixed at 42.

Stimulus balancing was introduced to improve
the distribution of legal operation and operand
source combinations.

## 6. Functional Coverage

The coverage model evaluates:

- ALU operation
- Operand source
- Operation and operand source cross coverage
- Shift amount categories

The illegal SUB immediate combination is excluded.

Functional coverage improved from 75.66% to 100%
after stimulus balancing for 1000 vectors.

## 7. Structural Coverage

Structural coverage was evaluated using Synopsys
VCS and URG.

The evaluated metrics include:

- Line coverage
- Condition coverage
- Branch coverage
- Toggle coverage

The 100000-vector experiment achieved 100%
in these reported metrics for the ALU wrapper.

## 8. Fault Injection

Transient single-bit faults were modeled using
SystemVerilog force and release statements.

The target was the internal second ALU operand.

Each experiment inverted one of its 32 bits
during the first ADD transaction.

The fault was released after the sampling edge.

## 9. Fault Detection

The UVM scoreboard compares the observed output
against the expected fault-free result.

A mismatch indicates an observable error.

The original campaign detected all 32 injected
faults under the selected experimental conditions.

## 10. Experimental Reproducibility

The fault campaign was automated using Bash.

A Python analysis script validates:

- Selected fault bit
- Single-bit inversion
- Fault release
- Expected scoreboard summary

The repeated campaign validated 32 of 32 experiments.

## 11. Experimental Results

| Vectors | Passed | Failed | Coverage | CPU Time |
|---:|---:|---:|---:|---:|
| 22 | 22 | 0 | 100% | 0.30 s |
| 1000 unbalanced | 1000 | 0 | 75.66% | 0.56 s |
| 1000 balanced | 1000 | 0 | 100% | 0.60 s |
| 10000 | 10000 | 0 | 100% | 1.95 s |
| 100000 | 100000 | 0 | 100% | 17.49 s |

CPU times are individual simulation measurements.

## 12. Tools

- SystemVerilog
- UVM 1.2
- Synopsys VCS W-2024.09-SP2-3
- Synopsys URG
- CADMICRO/UFRGS
- Python 3
- Matplotlib
- Bash
- Git and GitHub

## 13. Limitations

The results apply to the isolated ALU wrapper
and the implemented coverage model.

The fault campaign targets one combinational
signal during one specific transaction.

The observed detection rate cannot be generalized
to the complete processor or physical SEUs.

Random experiments used a single fixed seed.

CPU measurements do not establish statistical
performance variability.

## 14. Future Work

- Integration with the complete RVX processor
- Multiple random seeds
- Additional fault locations and operations
- Fault masking and propagation analysis
- Comparative evaluation of Golden, GTMR and DTMR

The final research scope remains subject to
academic supervision and approval.

## 15. Current Status

ALU functional verification completed.

Initial fault injection campaign completed.

Repeated fault campaign validated.

Scientific documentation in preparation.

