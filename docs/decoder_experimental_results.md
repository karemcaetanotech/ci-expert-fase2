# Instruction Decoder Experimental Results

## Objective

Evaluate the effect of stimulus generation strategies and verification
observability on the functional verification of the RVX instruction
decoder using SystemVerilog and UVM.

## Experimental Scope

The verification environment exercises the decoder logic within the
original RVX RTL through hierarchical instruction stimulation.

The reference model verifies instruction classification, immediate format
and illegal instruction detection.

The extended scoreboard additionally checks register addresses and ALU
operation codes for valid register-based OP instructions.

## Functional Validation

- RTL smoke testing: 21 directed cases passed.
- UVM directed testing: 42 cases passed.
- Extended scoreboard regression: 9,000 transactions passed.
- No unexpected UVM errors or fatal errors in the extended regression.

## Verification Strategy Comparison

Each strategy was evaluated using 1,000 test vectors per run and
three seeds: 7, 42 and 123.

| Strategy | Mean Coverage | Standard Deviation | Mean CPU Time |
|---|---:|---:|---:|
| Uniform random | 62.50% | 1.95 | 0.410 s |
| Balanced random | 66.67% | 0.36 | 0.463 s |
| Hybrid | 100.00% | 0.00 | 0.490 s |

The hybrid strategy combines 42 directed cases and 958 random vectors.
The directed suite alone also achieves 100% of the defined functional
coverage bins.

## Fault Observability Experiment

Three observation levels were evaluated using the same directed sequence,
seed and single-bit instruction fault model.

| Observability Level | Injected | Detected | Detection Rate |
|---|---:|---:|---:|
| Baseline | 32 | 13 | 40.62% |
| Register address checks | 32 | 28 | 87.50% |
| Register and ALU control checks | 32 | 32 | 100.00% |

The extended observation configuration detected 19 additional faults
compared with the baseline configuration.

No invalid runs were identified by the experimental analysis.

## Limitations

The fault campaign targets one selected ADD instruction
(0x002081b3), independently flipping each of its 32 bits.

The results demonstrate improved fault observability within this
specific experimental configuration. They do not establish processor-wide
fault coverage or hardware fault tolerance.

Functional coverage refers to the defined covergroup bins and does not
imply complete functional correctness.

Code coverage reports were generated for the earlier decoder environment.
They must not be interpreted as coverage of the entire RVX processor
under architectural instruction execution.

CPU time values are specific to the simulation environment.

## Experimental Evidence

- results/analysis/decoder/
- results/evidence/decoder_observability_evidence.txt
- results/evidence/decoder_regression_evidence.txt
- results/evidence/decoder_coverage_evidence.txt

## Tools

- SystemVerilog
- UVM 1.2
- Synopsys VCS W-2024.09-SP2-3
- Synopsys URG
- Python and Matplotlib
- CADMICRO/UFRGS
