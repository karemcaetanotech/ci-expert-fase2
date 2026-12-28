# Coverage-Driven UVM Verification and Fault Injection of RVX RISC-V Functional Units

## Research Context

CI-Expert Microelectronics Residency Program
Federal University of Rio Grande do Sul (UFRGS), Brazil.

Author: Karem Patricia dos Santos Caetano

## Abstract

This project presents a coverage-driven functional
verification methodology using SystemVerilog and
Universal Verification Methodology (UVM).

The experimental scope focuses on an isolated 32-bit
Arithmetic Logic Unit (ALU) derived from the RVX
RISC-V processor.

The methodology combines directed testing,
constrained-random verification, coverage analysis,
and single-bit fault injection.

## Verification Architecture

![UVM Verification Architecture](docs/arquitetura-uvm-alu-rvx.png)

- SystemVerilog RTL and interface
- UVM transaction and sequence
- Constrained-random stimulus generation
- Sequencer and driver
- Monitor and scoreboard
- Functional coverage subscriber
- UVM agent and environment
- Automated fault injection
- Python-based experimental analysis

## Experimental Results

| Experiment | Vectors | Passed | Functional Coverage | CPU Time |
|---|---:|---:|---:|---:|
| Directed validation | 22 | 22 | 100% | 0.30 s |
| Random before balancing | 1000 | 1000 | 75.66% | 0.56 s |
| Balanced random | 1000 | 1000 | 100% | 0.60 s |
| Balanced random | 10000 | 10000 | 100% | 1.95 s |
| Balanced random | 100000 | 100000 | 100% | 17.49 s |

Balancing the random stimulus improved functional
coverage by 24.34 percentage points for 1000 vectors.

## Fault Injection Campaign

A transient single-bit fault was injected into
each of the 32 bit positions of the internal
second ALU operand during the first ADD transaction.

- Injected faults: 32
- Detected faults in the original campaign: 32
- Observed detection rate: 100%
- Repeated and validated experiments: 32/32

## Scientific Figures

### Fault Detection

![Fault Detection](results/analysis/fault_detection.png)

### Verification Scalability

![Scalability](results/analysis/scalability.png)

## Tools and Technologies

- SystemVerilog
- UVM 1.2
- Synopsys VCS W-2024.09-SP2-3
- Synopsys URG
- Python 3
- Matplotlib
- Bash
- Git and GitHub

## Repository Structure

- rtl/: RTL source files
- verification/: UVM verification components
- scripts/: Compilation and experiment automation
- docs/: Methodology and technical documentation
- papers/: Research references
- fault-injection/: Fault injection planning
- results/analysis/: Experimental data and figures

## Reproducing the Experiments

Compile the verification environment:

    bash scripts/compile_alu.sh

Execute constrained-random verification:

    bash scripts/run_alu.sh random 1000 42

Execute the automated fault campaign:

    bash scripts/run_fault_campaign.sh

Analyze the generated campaign directory:

    python3 scripts/analyze_fault_campaign.py CAMPAIGN_DIRECTORY

Replace CAMPAIGN_DIRECTORY with the actual output
directory reported by the campaign script.

A compatible licensed VCS environment is required.
Use a new experiment directory when repeating runs.

## Limitations and Future Work

Functional coverage is restricted to the defined verification requirements
and coverage models of each functional unit.

The ALU environment uses an extracted combinational wrapper.
The immediate generator and decoder environments exercise logic within
the original RVX RTL through hierarchical stimulation.

These experiments do not replace processor-level architectural
verification.

The fault campaigns evaluate specific single-bit fault models
and do not establish processor-wide fault tolerance or physical SEU behavior.

Future work includes broader architectural verification and additional fault models.

Comparative evaluation of Golden, GTMR and DTMR remains a future research
direction, subject to the availability of the corresponding RTL versions.

## Project Status

- ALU verification: completed within the isolated scope
- Immediate generator verification: completed within the defined scope
- Instruction decoder verification: completed within the defined scope
- Functional coverage and fault injection: evaluated
- Branch decision logic: completed within the defined scope
- Integrated processor verification: directed program validated
- Scientific paper: in preparation
- Scientific poster: in preparation

## Immediate Generator Verification

The Immediate Generator was verified directly within the original
RVX RTL using hierarchical stimulus injection and an independent
reference model.

| Experiment | Vectors | Passed | Coverage | CPU Time |
|---|---:|---:|---:|---:|
| Directed RTL baseline | 19 | 19 | N/A | 0.23 s |
| UVM directed | 29 | 29 | 100% | 0.50 s |
| Random | 1000 | 1000 | 60.62% | 0.49 s |
| Random | 10000 | 10000 | 65.62% | 0.98 s |
| Random | 100000 | 100000 | 83.12% | 6.43 s |
| Hybrid | 1029 | 1029 | 100% | 0.43 s |
| Final directed | 29 | 29 | 100% | 0.34 s |

The random and hybrid experiments used seed 42.

### Fault Injection

A 32-bit single-bit fault injection campaign was performed on
the internal I-Type immediate signal.

- Injected faults: 32
- Detected faults: 32
- Detection rate for the evaluated campaign: 100%

### Experimental Analysis

![Immediate Generator Coverage](results/analysis/immediate/coverage_comparison.png)

![Verification Scalability](results/analysis/immediate/scalability.png)

### Limitations

Functional coverage refers to the defined coverage bins.
Hierarchical stimulus injection isolates the target functional
unit and does not constitute integrated processor verification.
Fault detection results apply only to the evaluated fault model.

## Instruction Decoder Verification

The instruction decoder was verified using a UVM environment connected
to the original RVX RTL.

The experimental evaluation includes directed tests, randomized stimulus,
multiple seeds and fault observability analysis.

### Verification Strategy Comparison

![Decoder verification strategy](results/analysis/decoder/strategy_comparison.png)

### Fault Observability

![Decoder fault observability](results/analysis/decoder/fault_observability.png)

| Observation Level | Detected Faults | Detection Rate |
|---|---:|---:|
| Baseline | 13/32 | 40.62% |
| Register checks | 28/32 | 87.50% |
| Register and ALU control checks | 32/32 | 100.00% |

These results apply to the selected ADD instruction and the defined
single-bit instruction fault model.

See the [decoder experimental results](docs/decoder_experimental_results.md)
and [verification plan](docs/verification_plan_decoder.md) for details.

## Branch Decision Logic Verification

The UVM environment validates conditional branches, unconditional
jumps, signed and unsigned comparisons, and illegal branch encodings.

### Stimulus Strategy Comparison

![Branch strategy comparison](results/analysis/branch/strategy_comparison.png)

### Fault Sensitivity

![Branch fault sensitivity](results/analysis/branch/fault_sensitivity.png)

The campaign detected 66 of 192 injected single-bit operand faults.
Detection depends on the instruction and selected operand values.

See the [experimental results](docs/branch_experimental_results.md)
for methodology, evidence and limitations.

## Integrated RVX Verification

A directed program containing 23 encoded RISC-V instructions was
executed through the original processor memory interface.

The architectural signature was verified under four deterministic
memory latency configurations.

![Memory latency](results/analysis/integration/memory_latency.png)

| Additional wait cycles | Observed cycles | Passed |
|---|---:|---:|
| 0 | 29 | 6/6 |
| 1 | 54 | 6/6 |
| 3 | 104 | 6/6 |
| 7 | 204 | 6/6 |

The final unit regression passed all 160 directed transactions
across the four UVM environments.

See the [integration results](docs/rvx_integration_results.md).

The implemented experimental scope is technically validated.
These results do not establish exhaustive RV32I compliance or
processor-wide fault tolerance.
