# APB Verification Methodologies

## Overview

This repository explores two different verification approaches for an AMBA APB master-slave design using SystemVerilog:

1. **Layered SystemVerilog Testbench** – A modular testbench developed using transaction-based components such as generator, driver, monitor, scoreboard, functional coverage and assertions.

2. **UVM-Based Verification Testbench** – A reusable component-oriented verification environment developed using Universal Verification Methodology (UVM), incorporating sequences, sequencer, driver, monitor, scoreboard, functional coverage and assertions.

Both approaches use the same APB master and slave RTL, allowing the verification methodologies to be explored independently while maintaining a common Design Under Test (DUT).

## Repository Structure

```text
APB-Verification-Methodologies/
│
├── README.md
│
├── RTL/
│   └── design.sv
│
├── Layered-SystemVerilog-Testbench/
│   ├── README.md
│   ├── tb/
│   └── results/
│
└── UVM-APB-Verification/
    ├── README.md
    ├── tb/
    └── results/
```

## Verification Approaches

### 1. Layered SystemVerilog Testbench

A modular SystemVerilog testbench implementing transaction generation, stimulus driving, monitoring, scoreboard-based checking, functional coverage and SystemVerilog Assertions.

[View Layered SystemVerilog Testbench](./Layered-SystemVerilog-Testbench/README.md)

### 2. UVM-Based APB Verification Testbench

A UVM-based verification environment using sequences, sequencer, driver, monitor, agent, scoreboard and subscriber-based functional coverage, along with SystemVerilog Assertions.

[View UVM-Based APB Verification Testbench](./UVM-APB-Verification/README.md)

## Design Under Test

The shared APB design consists of:

- APB Master
- APB Slave
- Memory-mapped registers: CTRL, STATUS, DATA and CONFIG
- Read and write operations
- Byte-level write strobes
- Error response generation
- Wait-state handling

The RTL implementation is available in the `RTL/` directory.

## Tools and Technologies

- SystemVerilog
- Universal Verification Methodology (UVM 1.2)
- Synopsys VCS
- EDA Playground
- SystemVerilog Assertions (SVA)
- Functional Coverage