# Coverage-Driven UVM Verification and Fault Injection of an RVX RISC-V ALU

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

The reported coverage applies only to the implemented
coverage model and isolated ALU.

The fault campaign evaluates a specific combinational
signal and transaction. It does not establish
processor-wide fault tolerance or physical SEU behavior.

Future work includes integration with the complete
RVX processor and comparative evaluation of the
Golden, GTMR and DTMR architectures.

## Project Status

- ALU verification environment: completed
- Functional and structural coverage: evaluated
- Fault injection campaign: completed
- Experimental reproducibility: validated
- Scientific paper: in preparation
- Scientific poster: in preparation

