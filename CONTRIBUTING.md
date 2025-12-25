# Contributing

Thanks for taking a look.

## Ground rules

- Keep changes focused and easy to review.
- Avoid committing generated Quartus outputs (`db/`, `incremental_db/`, `output_files/`, `simulation/`).
- Prefer small, verifiable RTL changes with testbench updates when applicable.

## Suggested workflow

1. Create a branch for your change.
2. Update/extend the relevant testbench (`tb_single_cycle_cpu.v` / `tb_pipelined_cpu.v`) if behavior changes.
3. Include screenshots/waveform evidence only when it adds value.
