# UVM-Based APB Verification Testbench

## Overview

This project implements a UVM-based verification environment for an AMBA APB master-slave design using SystemVerilog and UVM.

The testbench uses a modular UVM architecture to generate and drive APB transactions, monitor bus activity, check expected versus actual results, and measure functional coverage.

Both directed and constrained-random transactions are used to verify register access operations, byte-strobe functionality, wait-state behaviour, and error responses.

## Design Under Test (DUT)

The APB slave contains four memory-mapped registers:

| Register | Address | Access Type |
| -------- | ------- | ----------- |
| CTRL     | 0x00    | Read/Write  |
| STATUS   | 0x04    | Read Only   |
| DATA     | 0x08    | Read/Write  |
| CONFIG   | 0x0C    | Read/Write  |

The design supports:

- APB SETUP and ACCESS phases.
- Slave wait states (configured as 2 cycles).
- Read and write transactions.
- Byte-level write strobes through PSTRB.
- Error responses through PSLVERR.
- Back-to-back APB transfers.

## Verification Architecture

The testbench follows a modular UVM architecture consisting of:

- **Sequence Item:** Defines APB transaction fields, including address, read/write control, write data and byte strobes.
- **Sequencer:** Supplies transactions from sequences to the driver.
- **Sequence:** Generates directed PSTRB transactions followed by constrained-random APB transactions.
- **Driver:** Drives transaction inputs to the APB master through the virtual interface.
- **Monitor:** Observes completed APB transactions and publishes them through an analysis port.
- **Agent:** Encapsulates the sequencer, driver and monitor.
- **Scoreboard:** Maintains an expected register model and compares expected and actual read data, while checking error responses.
- **Subscriber:** Collects functional coverage using covergroups and cross coverage.
- **Environment:** Instantiates and connects the agent, scoreboard and coverage subscriber.
- **Assertions:** Checks APB protocol phases, wait-state signal stability, error responses, register behaviour and byte-strobe functionality.

## Verification Scenarios

The testbench verifies the following scenarios:

1. Read and write accesses to the implemented registers.
2. Read-only STATUS register behaviour.
3. APB wait-state handling.
4. Back-to-back transfers.
5. Byte-level write operations using PSTRB.
6. All 15 non-zero PSTRB patterns for DATA register writes.
7. PSLVERR generation for invalid write operations.
8. Expected versus actual read-data comparison.

## Functional Coverage

Functional coverage is implemented using a UVM subscriber connected to the monitor's analysis port.

The coverage model tracks:

- Register address coverage.
- Read/write operation coverage.
- Address × read/write cross coverage.
- PSTRB patterns for DATA writes.
- PSLVERR response coverage.

### Coverage Results

| Coverage Group                | Achieved |
| ----------------------------- | -------: |
| Address Coverage              |     100% |
| Read/Write Coverage           |     100% |
| Address × Read/Write Coverage |     100% |
| PSTRB Coverage                |     100% |
| PSLVERR Coverage              |     100% |

## Simulation Results

The UVM regression completed with the following results:

| Metric                  |           Result |
| ----------------------- | ---------------: |
| Total Transactions      |              115 |
| Read Transactions       |               57 |
| Write Transactions      |               58 |
| Passed Transactions     |              115 |
| Failed Transactions     |                0 |
| Final Scoreboard Status | ALL TESTS PASSED |

### UVM Report Summary

| Severity    | Count |
| ----------- | ----: |
| UVM_INFO    |   264 |
| UVM_WARNING |     0 |
| UVM_ERROR   |     0 |
| UVM_FATAL   |     0 |

## Results and Waveforms

The `results/` directory contains simulation evidence:

-  Scoreboard summary and functional coverage results.
-  UVM report summary showing simulation warnings, errors and fatal counts.
-  APB waveform showing protocol signal activity.

## Tools and Technologies

- SystemVerilog
- Universal Verification Methodology (UVM 1.2)
- Synopsys VCS
- EDA Playground
- EPWave / VCD waveform viewer
- SystemVerilog Assertions (SVA)
