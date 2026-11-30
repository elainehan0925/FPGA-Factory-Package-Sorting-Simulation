# FPGA Factory Package Sorting Simulation

An ECE241 Verilog project that models a factory conveyor sorting packages into two bins. The design combines package generation, conveyor movement, bin counters, keyboard input, automatic/manual sorting, and a VGA display.

## Features

- **Automatic sorting:** routes type 0 packages to bin A and type 1 packages to bin B when the destination bin has space.
- **Manual sorting:** records a bin selection and checks it against the package type and bin capacity.
- **Sorting control:** coordinates conveyor movement, bin increments, and manual transfers. Movement is gated by reset, run enable, the timing pulse, and the error-stop signal.
- **Error indication:** the integrated top level latches a sorting error, stops movement, and flashes the LEDs until reset.
- **VGA output:** displays conveyor contents and bin counts.

## Repository layout

| Path | Contents |
| --- | --- |
| [Milestone 1](Milestone%201/) | Foundational modules and testbenches for package generation, timing, conveyor movement, bin counting, user input, and VGA. |
| [Milestone 2](Milestone%202/) | Automatic sorting, manual sorting, sort control, their three testbenches, and the updated VGA conveyor module. |
| [Integration/top/top.v](Integration/top/top.v) | Top level connecting keyboard input, timing, package generation, conveyor, bins, sorting logic, error indication, and VGA. |
| [legacy-backups](legacy-backups/) | Preserved earlier source versions. |
| [source-manifest.csv](source-manifest.csv) | Original source paths, uploaded paths, and SHA-256 hashes. |

### Milestone 2 modules

| Module | Purpose |
| --- | --- |
| `automatic_sorting_system` | Chooses the destination bin and reports whether an automatic transfer is valid. |
| `manual_sorting_system` | Stores the user's selection, validates a manual transfer, and reports a wrong-bin selection. |
| `sort_control` | Selects automatic or manual results and generates movement, transfer, and bin increment signals. |
| `vga_conveyor` | Renders conveyor slots, package types, and bin counts. |

## Building and simulation

This repository is a **source-only archive**, not a complete standalone Quartus project.

For an integrated build, use `Integration/top/top.v`, the Milestone 2 sorting and VGA modules, and compatible foundational modules from Milestone 1. Select one definition of each module: the milestone folders contain alternative versions and should not all be compiled into one library.

The integrated design also requires the matching course support files, including the PS/2 controller, VGA adapter/controller/address translator, generated PLL, and memory images. These dependencies, Quartus project configuration, and board pin assignments must be supplied separately. Simulation of vendor components may require Intel simulation libraries.

For module-level simulation, compile a selected module with its corresponding testbench in ModelSim/Questa. Testbenches are included for the automatic sorting system, manual sorting system, and sort controller; their presence does not imply a passing test run.

Generated Quartus/ModelSim files, waveforms, project UI state, bundled examples, and assignment PDFs are excluded. No new simulation or FPGA validation was performed as part of this upload or README update.

## Version notes

Earlier Milestone 1 VGA/top-level variants have interface differences documented in [README.txt](README.txt). The uploaded `Integration/top/top.v` declares eight-bit VGA RGB outputs. Match module interfaces when selecting sources for a build.

## Credits

This is a collaborative ECE241 project. My project partner, **Rhett Zhang**, contributed the **package generator**, **second counter (`sec_counter`)**, and **part of the VGA implementation**.

The custom VGA implementation also adapts supplied example code; existing attribution is preserved.

See [README.txt](README.txt) for additional archive notes.
