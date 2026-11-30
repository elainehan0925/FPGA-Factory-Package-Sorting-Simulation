# FPGA Factory Package Sorting Simulation

An ECE241 Verilog project modelling a factory conveyor that sorts packages into two bins, with keyboard input, automatic/manual sorting, bin counters, and VGA output.

## Features

- **Pseudorandom arrivals and types:** two continuously running 16-bit LFSRs select whether a package arrives and its type at each eligible movement.
- **Automatic sorting:** type 0 goes to bin A; type 1 goes to bin B, provided the destination has space.
- **Manual sorting:** validates the user's bin selection and reports incorrect sorting.
- **Conveyor control:** coordinates movement and transfers with run, reset, and error-stop signals.
- **VGA output:** displays conveyor packages and bin counts.
- **Error indication:** the published integrated top level latches sorting errors and flashes the LEDs until reset.

## Source layout

Sources are organized by function, with one active version of each module.

| Folder | Purpose |
| --- | --- |
| [src/top](src/top/) | Integrated top-level wiring; start with `top.v`. |
| [src/package_generator](src/package_generator/) | Random package generator and its two LFSR modules. |
| [src/conveyor](src/conveyor/) | Eight-slot conveyor state and movement. |
| [src/sorting](src/sorting/) | Automatic sorting, manual sorting, and transfer control. |
| [src/bins](src/bins/) | Bin counts and full/empty indicators. |
| [src/timing](src/timing/) | Fixed one-second pulse generation. |
| [src/input](src/input/) | Keyboard command registration. |
| [src/display](src/display/) | VGA conveyor and bin rendering. |
| [tb](tb/) | Module testbenches, grouped by the same functions. |
| [scripts](scripts/) | ModelSim simulation commands. |
| [archive](archive/) | Distinct earlier implementations and backup sources, grouped by function. |

Identical old copies have been consolidated. [source-manifest.csv](source-manifest.csv) maps every previous source path to its new location and records SHA-256 hashes. Original milestone names appear only as provenance in that mapping.

## Random package generation

`src/package_generator/PackageGenerator.v` contains `packageGenerator`, `lfsr_16bit1`, and `lfsr_16bit2`. Its contents preserve the saved local implementation:

| LFSR | Seed | XOR feedback bits | State period for this seed |
| --- | --- | --- | --- |
| Arrival | `16'hAD1F` | 15, 13, 6, 7 | 4,095 |
| Type | `16'hAF5B` | 15, 12, 3, 7 | 16,383 |

The periods were checked by enumerating each shift/XOR recurrence until its seed repeated; these configurations are not maximal-length 16-bit LFSRs.

The generator asserts `package_status` only when reset is inactive, movement is enabled, the system is running, the conveyor is available, and the arrival bit is high. `package_type` directly follows the second LFSR output. The conveyor captures both signals on the rising clock edge of an enabled movement.

Both LFSRs continue advancing while the conveyor is stopped. Stored conveyor packages remain unchanged. Reset restarts the same deterministic sequences; these are pseudorandom sources, not independent true randomness. Arrivals are tied to movement opportunities, not an independent real-time arrival queue.

## Run the package-generator testbench

From the repository root in the ModelSim Transcript:

```tcl
do scripts/run_package_generator.do
```

The script compiles the generator and testbench, adds the signals to the waveform viewer, and runs until `$stop`. Inspect package status and type at rising clock edges when `pulse` is high.

The testbench exercises stopped operation, missing movement pulses, random arrivals, unavailable conveyor space, resume, and reset. It uses waveform inspection rather than automatic assertions.

Validation for this update: ModelSim Intel FPGA Edition 10.5b compiled the saved generator and testbench with zero errors/warnings and ran to `$stop` at 10,780 ns with zero errors/warnings. This was a module-level run, not an integrated FPGA build.

## Build dependencies

This is a source-only repository. Use the active modules under `src/` for integration; do not compile `archive/` with them, because older files define duplicate modules and may use different interfaces.

A board build still needs the matching course PS/2 controller/support modules, VGA adapter/controller/address translator, PLL, memory images, Intel libraries where applicable, and Quartus device/pin/project configuration. Those dependencies and generated build products are not included.

The local Quartus project folders have not been moved by this GitHub reorganization. A new checkout needs project source paths configured for the `src/` layout. Automatic speed control discussed as a future extension is not implemented in this upload.

## Credits

This is a collaborative ECE241 project. My project partner, **Rhett Zhang**, contributed the **package generator**, **second counter (`sec_counter`)**, and **part of the VGA implementation**.

The custom VGA implementation also adapts supplied example code; existing attribution is preserved.
