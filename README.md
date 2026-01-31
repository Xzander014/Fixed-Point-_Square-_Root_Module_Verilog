Fixed-Point Square Root (Verilog)

A **parameterized, synthesizable fixed-point square root module** implemented in Verilog using the **non-restoring square root algorithm**.
Designed for clarity, determinism, and easy simulation with **Icarus Verilog**.

The module computes the integer square root of an unsigned fixed-point input over multiple clock cycles and asserts a `done` signal when the result is ready.

---

## Features

* Parameterizable input width
* Non-restoring square root algorithm
* Fully synchronous, synthesizable RTL
* Simple 3-state FSM (IDLE → CALC → FINISH)
* Deterministic latency: `WIDTH / 2` clock cycles
* Compatible with Icarus Verilog and GTKWave

---

## Algorithm Overview

This design uses the **non-restoring square root algorithm**, which:

* Builds the result **bit-by-bit**, MSB to LSB
* Uses a signed remainder to decide add vs subtract
* Avoids multipliers and division
* Is well-suited for hardware implementation

Each iteration:

* Shifts the remainder left by 2 bits
* Conditionally adds or subtracts `(4 × root + constant)`
* Appends one bit to the result

---

## Module Interface

```verilog
module fixed_sqrt #(
    parameter WIDTH = 32  // Must be even
)(
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire                 start,
    input  wire [WIDTH-1:0]     data_in,
    output reg  [WIDTH/2-1:0]   root_out,
    output reg                  done
);
```

### Signal Description

| Signal     | Direction | Description                      |
| ---------- | --------- | -------------------------------- |
| `clk`      | Input     | System clock                     |
| `rst_n`    | Input     | Active-low reset                 |
| `start`    | Input     | Starts computation               |
| `data_in`  | Input     | Unsigned fixed-point input       |
| `root_out` | Output    | Square root result               |
| `done`     | Output    | High for one cycle when finished |

---

## Latency

* **Computation cycles:** `WIDTH / 2`
* Example:

  * `WIDTH = 32` → 16 clock cycles
  * `WIDTH = 16` → 8 clock cycles

---

## Project Structure

```text
.
├── fixed_sqrt.v        # RTL module
├── tb_fixed_sqrt.v     # Testbench
├── README.md
├── .gitignore
```

Generated files (not committed):

* `sim.out`
* `*.vcd`

---

## Simulation (Icarus Verilog)

### Prerequisites

```bash
sudo dnf install iverilog gtkwave   # Fedora
# or
sudo apt install iverilog gtkwave   # Ubuntu
```

### Compile

```bash
iverilog -g2012 fixed_sqrt.v tb_fixed_sqrt.v -o sim.out
```

### Run

```bash
vvp sim.out
```

### View Waveforms

```bash
gtkwave wave.vcd
```

---

## Example Usage

```verilog
data_in = 32'd144;
start   = 1;
```

Output:

```text
root_out = 12
done = 1
```

---

## Design Notes

* `WIDTH` must be **even**
* Input is treated as **unsigned**
* Output is the integer square root (truncated)
* Designed for learning, extension, and synthesis
* Suitable for FPGA or ASIC pipelines

---

## Possible Extensions

* Fixed-point fractional support
* Pipelined version
* Valid/ready handshake
* Signed input support
* AXI-Stream wrapper

---

## License

MIT (or specify your preferred license)

---
