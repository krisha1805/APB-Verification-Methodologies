# APB Protocol Verification – Layered SystemVerilog Testbench

## Overview

This project implements a **layered SystemVerilog testbench** to verify an AMBA APB4 master-slave design.

The testbench follows a modular verification architecture consisting of a transaction generator, driver, monitor, scoreboard, functional coverage, and SystemVerilog Assertions (SVA).

It generates directed and constrained-random APB transactions to verify read and write operations, register accesses, byte-strobe functionality, and error responses.

## Design Under Test (DUT)

The design consists of an APB master and an APB slave with four memory-mapped registers:

| Register | Address | Access     |
| -------- | ------- | ---------- |
| CTRL     | 0x00    | Read/Write |
| STATUS   | 0x04    | Read-only  |
| DATA     | 0x08    | Read/Write |
| CONFIG   | 0x0C    | Read/Write |

The design supports:

- APB setup and access phases.
- Wait-state handling through PREADY.
- Byte-level write control using PSTRB.
- Error responses through PSLVERR.
- Back-to-back transfers.

## Verification Architecture

The layered testbench consists of the following components:

- **Transaction:** Represents APB read and write transactions.
- **Generator:** Generates directed and constrained-random transactions.
- **Driver:** Drives transaction signals to the DUT through the APB interface.
- **Monitor:** Observes APB bus activity and collects completed transactions.
- **Scoreboard:** Maintains an expected register model and compares expected and actual read data.
- **Coverage:** Tracks address/direction combinations, PSTRB, and PSLVERR coverage.
- **Assertions:** Checks selected APB protocol conditions.
- **Environment:** Instantiates and connects verification components using mailboxes.

## Verification Scenarios

The testbench exercises:

- APB read and write transactions.
- Accesses to all four memory-mapped registers.
- Byte-strobe-controlled writes to the DATA register.
- Read-only register write error handling.
- Invalid address error handling.
- Constrained-random transaction generation.
- Back-to-back APB transfers.

## Simulation Results

The testbench was simulated using Synopsys VCS through EDA Playground.

### Transaction Summary

| Metric                 | Result |
| ---------------------- | -----: |
| Transactions generated |    500 |
| Transactions checked   |    500 |
| Passed transactions    |    500 |
| Failed transactions    |      0 |
| Test status            |   PASS |

### Functional Coverage

| Coverage Metric         | Result |
| ----------------------- | -----: |
| PADDR × PWRITE coverage |   100% |
| PSTRB coverage          |   100% |
| PSLVERR coverage        |   100% |

*These percentages represent the coverage metrics implemented in this testbench and reported by the simulation.*

## Results and Waveforms

The `results/` directory contains:

- APB waveform showing protocol signal activity.
- Scoreboard output showing expected-versus-actual comparisons.
- Final transaction summary and coverage report.

## Tools and Technologies

- SystemVerilog
- Synopsys VCS
- EDA Playground
- EPWave
- SystemVerilog Assertions (SVA)
- Functional Coverage


