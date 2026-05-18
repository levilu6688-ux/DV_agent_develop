# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

NPU DAU (Data Aggregation Unit) block-level UVM verification environment. The DAU is part of the NPU (Neural Processing Unit) subsystem, handling data aggregation operations including padding, pix_repeat, max, topk, and transpose.

## Build & Run

Simulation is VCS-based, launched via the `makehack` command. Environment must be set up first:

```
source setenv.csh
```

**Single test:**
```
makehack -c dau_vsequence_topk_sweep_0_0_0_0_0 -sub submit_common -opt "FSDB=1 FIXED_OUT=SINGLE_CASE"
```

**Regression:**
```
makehack all -sub submit_common -opt "QUEUE=nightly -j 256 FIXED_OUT=TOPK_COMMON_REGR REPEAT=10"
```

**With bus-press condition:**
```
makehack -c dau_vsequence_topk_sweep_0_0_0_0_0 -sub submit_common -opt "FSDB=1 FIXED_OUT=TOPK_MS_SINGLE0 SIM_CMD_OPTION=+IC_DELAY=azero"
```

**Cycle check mode:**
```
makehack all -sub submit_common -opt "QUEUE=nightly -j 256 FIXED_OUT=TOPK_COMMON_REGR REPEAT=10 CYCLE_CHECK=1"
```

## Repository Structure

```
dau/testbench/
├── env/                    # UVM testbench environment
│   ├── dau_env.sv          # Top-level UVM env (scoreboard, checkers, agents, sequencer)
│   ├── dau_env_cfg.sv      # Environment configuration
│   ├── dau_scoreboard.sv   # Data integrity checking
│   ├── dau_nmc_checker.sv  # NMC (Non-Matching Check) checker
│   ├── dau_crc_mux_checker.sv  # CRC Mux checker
│   ├── dau_virtual_sequencer.sv
│   └── dau_if.sv / dau_internal_if.sv  # Interfaces
├── block/                  # Verification components
│   ├── dau_config/         # DAU configuration model
│   │   ├── dau_cfg/        # Config objects (dau_core_*, dmaocm_*, npu_dau_*)
│   │   ├── policy/         # Constraint randomization policies
│   │   └── covergroup/     # Functional coverage collectors
│   ├── policy_tree/        # Policy-based randomization tree mechanism
│   ├── data_mam/           # Data memory access manager (OCM data station)
│   ├── disp_agent/         # Dispatch agent (UVM agent for dispatching)
│   └── sm_model/           # Sync Manager model for pipeline sequencing
├── sequences/
│   ├── sequence/           # Base sequences (APB master, AXI slave, SM virtual sequences)
│   └── vsequence/          # Virtual sequences (test scenarios)
│       ├── function_vsequence/   # Functional tests (topk, padding, max, trans, pix_repeat)
│       ├── corner_vsequence/     # Corner/error tests (CRC, AXI errors, reset, jump)
│       ├── highbit_vsequence/    # High-bit-width tests
│       └── policy/               # Permit policies and node policies
├── testcase/               # Test classes (test_dau_base, corner cases)
├── testtop/                # Test harness, DUT connections, clock/reset generation
├── filelist/               # Compilation file lists
│   ├── tb.vc               # Testbench file list
│   └── dut.vc              # DUT RTL file list (references neutron_v7 design)
└── lib/                    # External libraries (yamm, svlib, cluelib)
```

## Architecture

### UVM Environment ([dau_env.sv](dau/testbench/env/dau_env.sv))
Top-level environment that instantiates:
- `amba_system_env` — SVT AMBA VIP for AXI/APB protocol interfaces
- `CDispAgent` — Dispatch agent for interrupt handling
- `dau_virtual_sequencer` — Main virtual sequencer routing to all sub-sequencers
- `CSmVSequencer` / `CSmSingleAgent` — Sync manager agents for EU (Execution Unit) pipeline control
- `dau_scoreboard` — OCM data integrity checking (conditional via `scoreboard_en`)
- `dau_nmc_checker` — Non-matching check for write DMA (conditional via `nmc_check_en`)
- `dau_cfg_coverage_collector` — Functional coverage collection
- `data_mam` — OCM (On-Chip Memory) data station for memory access management
- `svt_mem` — OCM memory model (2MB, 256-bit data width)

### Configuration Model ([dau_cfg_pkg.sv](dau/testbench/block/dau_config/dau_cfg_pkg.sv))
Config objects are organized as:
- `npu_dau_cfg` / `npu_dau_core_cfg` — Top-level NPU DAU configuration
- `dau_core_*_cfg` — Core operation configurations (common, max, padding, pix_repeat, start, topk, trans)
- `dmaocm_*_cfg` — DMA OCM configurations
- Policy classes provide constraint randomization in a two-tier system:
  - **Policy base** classes (in `block/dau_config/policy/`) define constraint distributions
  - **Permit policies** and **node policies** (in `sequences/vsequence/policy/`) configure which scenarios are active per test

### Policy Tree Mechanism ([policy_tree/](dau/testbench/block/policy_tree))
Enables hierarchical constraint randomization. Test configurations are expressed as a tree of policies that govern which config fields get randomized and with what distribution.

### Coverage Model ([covergroup/](dau/testbench/block/dau_config/covergroup))
Functional coverage groups via `cov_wrapper` classes for each config type. Coverage is collected by `dau_cfg_coverage_collector` and connected through the scoreboard and NMC checker.

### Stimulus Flow
1. `c_stimulus_pkg` generates randomized configuration stimuli
2. Virtual sequences map stimulus to protocol-level sequences (APB register writes, AXI data transfers)
3. `MapPidToSeqHandler` routes PIDs to sequence handlers
4. The `sm_model` coordinates EU pipeline handshake timing via sync manager agents

### Protocols
- **APB**: Register configuration interface (SVT APB VIP)
- **AXI**: Data transfer interface (SVT AXI VIP) — 3 slave ports for write DMA, read DMA, and microcode fetch
