
# Parameterized Synchronous FIFO IP using SystemVerilog

A parameterized synchronous FIFO (First-In, First-Out) design implemented using SystemVerilog, with functional verification and FPGA synthesis analysis using Xilinx Vivado 2025.2.

## Project Overview

This project focuses on designing and verifying a reusable synchronous FIFO IP with configurable data width and storage depth.

**Default Configuration:**
- Data Width: 8 bits
- FIFO Depth: 16 entries
- Target FPGA: Artix-7 (`xc7a35tcpg236-1`)
- Design Language: SystemVerilog

## Key Features

- Parameterized data width and FIFO depth
- Synchronous read and write operations
- Circular read and write pointer management
- Full and empty flag generation
- Programmable almost-full and almost-empty thresholds
- FIFO occupancy monitoring
- Overflow and underflow protection
- Simultaneous read/write support

## RTL Design

- `sync_fifo.sv` – Main FIFO RTL design
- `tb_sync_fifo.sv` – Functional verification testbench
- `fifo_constraints.xdc` – FPGA timing constraints

## Functional Verification

The testbench covers:
- Reset and initialization
- FIFO write and read operations
- Full condition and overflow check
- Empty condition and underflow check
- Simultaneous read/write operation
- Randomized testing

Simulation Tool: **Vivado XSim**

## Simulation Evidence

### FIFO Reset and Initialization
![FIFO Reset and Initialization](FIFO%20Reset%20and%20Initialization%20Waveform%20%288-bit%2C%2016-depth%29.png)

### FIFO Functional Simulation Waveform
![FIFO Functional Simulation](Fig11_FIFO_Functional_Simulation_Waveform_8bit_16depth.png)

### Synthesis Resource Utilization
![FIFO Synthesis Resource Utilization](Fig12_FIFO_Synthesis_Resource_Utilization_8bit_16depth.png)

### Timing Summary
![FIFO Timing Summary](Fig13_FIFO_Timing_Summary_8bit_16depth.png)

## FPGA Synthesis Results

Synthesis performed using Xilinx Vivado 2025.2 for the Artix-7 target device.

| Resource | Utilization | Percentage |
|---|---:|---:|
| LUTs | 28 | 0.13% |
| Flip-Flops | 25 | 0.06% |
| I/O | 39 | 36.79% |

## Timing Analysis

| Timing Metric | Result |
|---|---:|
| Worst Negative Slack (WNS) | +6.554 ns |
| Worst Hold Slack (WHS) | +0.074 ns |
| Worst Pulse Width Slack (WPWS) | +3.750 ns |

These are the recorded timing results for the applied design constraints and target device.

## Tools and Technologies

- SystemVerilog
- Xilinx Vivado 2025.2
- Vivado XSim
- RTL Design
- Functional Verification
- FPGA Synthesis
- Timing Analysis

## Learning Outcomes

- Synchronous FIFO architecture
- SystemVerilog RTL coding and parameterization
- Sequential logic and pointer management
- Functional verification and simulation debugging
- FPGA synthesis and resource utilization analysis
- Timing constraint and report interpretation

## Project Information

**Academic Program:** M.Tech VLSI  
**Institution:** COEP Technological University  
**Project Type:** VLSI Mini Project

**Note:** This project was simulated and synthesized for an Artix-7 target device. No physical FPGA hardware demonstration is claimed.
