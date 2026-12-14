# RVX Functional Verification Methodology

## 1. Research Title

Coverage-Driven UVM-Based Functional
Verification of the RVX RISC-V Processor.

## 2. Research Objective

Develop and evaluate a systematic,
reusable and coverage-driven functional
verification methodology for the RVX
RISC-V processor.

## 3. Specific Objectives

- Analyze the RVX RTL implementation.
- Identify functional requirements.
- Develop verification plans.
- Implement reusable UVM components.
- Execute directed and constrained-random tests.
- Measure functional and code coverage.
- Identify functional discrepancies.
- Document reproducible experimental results.

## 4. Initial Scope

The initial verification scope focuses
on the 32-bit Arithmetic and Logic Unit.

The directed test suite contains:

- 19 RV32I arithmetic and logic instructions.
- 10 register-based instructions.
- 9 immediate-based instructions.
- 3 additional boundary test cases.
- 22 directed test cases in total.

## 5. UVM Architecture

The verification environment includes:

- Sequence Item
- Sequence
- Sequencer
- Driver
- Monitor
- Scoreboard
- Agent
- Environment
- Test
- Functional Coverage
- SystemVerilog Interface
- Testbench Top

## 6. Verification Workflow

1. RTL and ISA analysis.
2. Requirements identification.
3. Verification plan development.
4. UVM environment implementation.
5. Compilation and simulation.
6. Results and coverage analysis.
7. Debugging and test refinement.
8. Results documentation.
9. Expansion to additional components.
10. Integrated processor verification.

![Verification Flow](rvx-functional-verification-flow.png)

## 7. Verification Metrics

- Number of planned test cases.
- Number of executed test cases.
- Number of passed tests.
- Number of failed tests.
- Functional coverage.
- Line coverage.
- Branch coverage.
- Condition coverage.
- Toggle coverage.
- Simulation execution time.
- Requirements coverage.

## 8. Planned Component Expansion

- Arithmetic and Logic Unit.
- Immediate Generator.
- Instruction Decoder.
- Branch Decision Logic.
- Register File.
- Writeback Multiplexer.
- Program Counter.
- Load Unit.
- Store Unit.
- Control and Status Registers.

The final scope will depend on available
resources and experimental feasibility.

## 9. Experimental Methodology

Directed testing will establish the
initial functional baseline.

Constrained-random testing will be
introduced to evaluate coverage growth
and explore additional input combinations.

Results will be collected and compared
using reproducible simulation configurations.

## 10. Scientific Contribution

The proposed contribution is a reusable
verification methodology supported by
requirements traceability, quantitative
coverage metrics and experimental evaluation.

Its novelty and effectiveness must be
established through literature review
and experimental results.

## 11. Limitations

The current ALU wrapper reproduces logic
extracted from the original RVX RTL.

Isolated wrapper verification does not
replace verification of the integrated
processor implementation.

Compilation, simulation and coverage
measurements remain pending.

## 12. Tools

- SystemVerilog
- UVM
- Synopsys VCS
- Synopsys Verdi
- CADMICRO/UFRGS
- Git
- GitHub
- Visual Studio Code
- Draw.io

## 13. Future Work

Fault injection and comparative analysis
of RVX Golden, GTMR and DTMR architectures
will be considered in future research.

The current priority is functional
verification of the RVX processor.

## 14. Current Status

Initial UVM implementation prepared.

Experimental validation pending.