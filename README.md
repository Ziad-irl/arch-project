# CPU Architectures (Verilog) — Single-Cycle + 5‑Stage Pipelined

This repository contains two implementations of a small educational CPU in Verilog:

- **Single-cycle CPU** (one instruction per clock)
- **5-stage pipelined CPU** (IF/ID/EX/MEM/WB) with **hazard detection + forwarding**

A full technical write-up is included as **`Technical_Report.pdf`**.

## What’s in here

```
Single cycle cpu/      # single-cycle implementation (Quartus project + RTL)
pipelined cpu/         # 5-stage pipelined implementation (Quartus project + RTL)
Technical_Report.pdf   # technical report (uploaded)
```

### Key RTL entry points

- Pipelined RTL top: `pipelined cpu/pipelined_cpu.v` (module `pipelined_cpu`)
- Single-cycle RTL core: `Single cycle cpu/single_cycle_cpuc.v` (module `single_cycle_cpuc`)

Each folder also contains supporting modules such as:
`alu.v`, `control.v`, `decoder.v`, `reg_file.v`, `instr_mem.v`, `data_mem.v`, etc.

## Tooling / prerequisites

- **Intel Quartus Prime** (project files: `.qpf` / `.qsf`)
- Optional for simulation:
  - **ModelSim / Questa** (commonly used with Quartus)
  - Or **Icarus Verilog + GTKWave** if you prefer an open-source flow (see notes below)

## How to open in Quartus

- Single-cycle project: open `Single cycle cpu/single_cycle_cpu.qpf`
- Pipelined project: open `pipelined cpu/pipelined_cpu.qpf`

From Quartus you can:
- Compile/synthesize
- Run native simulation flows (ModelSim integration)

## Simulation

### Testbenches included

- Single-cycle TB: `Single cycle cpu/tb_single_cycle_cpu.v`
- Pipelined TB: `pipelined cpu/tb_pipelined_cpu.v`

Both testbenches:
- Generate a VCD waveform (`*.vcd`)
- Perform a simple self-check by verifying expected stores in data memory

### Notes about single-cycle simulation

The provided single-cycle testbench instantiates `single_cycle_cpu` (a Quartus/ModelSim netlist module name in some flows).
If you want to simulate purely from the handwritten RTL, you can adapt the testbench to instantiate `single_cycle_cpuc`.

## Generated folders are ignored

This repo intentionally ignores build artifacts (Quartus `db/`, `incremental_db/`, `output_files/`, and `simulation/`) and LaTeX build outputs in `report/`.

## License

MIT (see `LICENSE`).
