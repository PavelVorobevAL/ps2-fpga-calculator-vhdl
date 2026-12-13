# FPGA Calculator in VHDL

A hardware calculator implemented in VHDL for the Terasic **DE10-Standard** FPGA board (Cyclone V `5CSXFC6D6F31C6`), controlled exclusively via a **PS/2 keyboard** with output displayed on four **7-segment displays** (`HEX3`–`HEX0`) and `KEY1` reset.

## Overview & Usage

* **Operands:** Two unsigned decimal integers (`0` to `99`, 8 bits each), with at most two digits per operand (any third digit before an operator or `Enter` is ignored, e.g., `123` stays `12`).
* **Operations:** Addition (`+`), subtraction (`-`), multiplication (`*`), and integer division (`/`).
* **Result:** Up to 16 bits (maximum `99 * 99 = 9801`), displayed on `HEX3`–`HEX0` once `Enter` is pressed.
* **Reset:** Press `ESC` on the PS/2 keyboard or `KEY1` on the board at any time to clear operands and start a new calculation.

## Video presentation

https://drive.google.com/file/d/1sCLcguzRV_b-D1pm1rS7DWey8N2U9IMw/view?usp=sharing


## Step-by-Step Example (`12 * 34 = 408`)

1. Type `1`, then `2` → `HEX3`–`HEX2` show `12` (`HEX3`–`HEX0` show `1200`).
2. Press `*` → operator is saved and input moves to Operand 2.
3. Type `3`, then `4` → `HEX3`–`HEX0` show `1234`.
4. Press `Enter` → operands disappear and `HEX3`–`HEX0` show `0408`.
5. Press `ESC` or `KEY1` → clears state and operands back to `0000`.

## Display Behavior (`HEX3`–`HEX0`)

| Mode / Condition | `HEX3` | `HEX2` | `HEX1` | `HEX0` | Notes |
| :--- | :---: | :---: | :---: | :---: | :--- |
| Entering operands (`show_result = 0`) | `op1` tens | `op1` units | `op2` tens | `op2` units | Shows `1234` for `12` and `34` |
| Standard result (`show_result = 1`) | Digit 3 | Digit 2 | Digit 1 | Digit 0 | Shows `0408` for `12 * 34 = 408` |
| Negative subtraction (`a < b`, e.g., `1 - 99`) | Off | `-` (seg `g`) | Magnitude tens | Magnitude units | Shows `- 98` (`HEX3` blank, `HEX2` shows `-`) |
| Division by zero (`b = 0`, e.g., `7 / 0`) | `-` | `-` | `-` | `-` | `div_error = 1`, result `0`, all four displays show `-` |

## Architecture

* **PS/2 Input & Scancode Decoding (`keyboard.vhd`, `scancode_decoder.vhd`):** Reads `PS2_CLK` and `PS2_DAT` and outputs `keydigit` (4 bits), `keyevent`, and a single-cycle `keytrigger`. Numpad keys and `ESC` are supported, while `IDLE` handling ensures `E0`-prefixed keys (`4A` and `5A`) are distinguished from non-prefixed keys.
* **Central Logic (`central_logic.vhd`):**
  * **State Machine:** Transitions across `INPUT_OP1`, `INPUT_OP2`, `FINISHED`, and `DO_RESET` using a registered state process, a combinational next-state process with top-level defaults to prevent latches, and a demultiplexer (`demux_process`) routing `keytrigger` to Operand 1 or Operand 2.
  * **Operand Storage:** Two `dec_shift_reg` instances (`N = 8`, `max = 99` / `x"63"`) that reject digits exceeding `99` and use a registered `clear` signal (`sr_reset <= reset or clear`) in `DO_RESET` to avoid reset glitches.
* **Arithmetic Unit (`arithmetic_unit.vhd`):** Uses `numeric_std` (`unsigned`) to compute `+`, `-`, `*`, and `/` with a 16-bit `result`, `negative` flag (set when `a < b` in subtraction, outputting `b - a`), and `div_error` flag (set when `b = 0` in division, outputting `0`).
* **Top Level (`calculator_top.vhd`):** Connects PS/2 input, `central_logic`, `dec8_to_7seg` (x2), `dec16_to_7seg`, and display multiplexing logic (`display_process`), inverting active-low reset (`reset <= not reset_N`) and active-low 7-segment outputs (`hex <= not seg`).

## Verification & Simulation

Subsystems are verified in ModelSim / Questa before board synthesis:

* **`arithmetic_unit_tb.vhd`:** Tests `12 + 34 = 46`, `99 + 99 = 198`, `50 - 8 = 42`, `8 - 50 = 42` (`negative = 1`), `99 * 99 = 9801`, `99 / 2 = 49`, and `7 / 0 = 0` (`div_error = 1`), holding each test case for `100 ns`.
* **`central_logic_tb.vhd`:** Simulates single-tick (`10 ns`) `keytrigger` pulses over `100 ns` key intervals, covering normal calculations (`5 + 3`, `12 * 34`, `1 - 99`, `99 / 2`, `7 / 0`), ignored inputs (third digit `123 -> 12`, `Enter` during `INPUT_OP1`, second operator in `12 + 70 = 82`, keys after `Enter`), and `ESC` / `reset` clearing (including mid-calculation `4 + 4`).

## Hardware & Toolchain

* **FPGA Board:** Terasic DE10-Standard (Cyclone V `5CSXFC6D6F31C6`)
* **Software:** Intel Quartus Prime and ModelSim / Questa 

## How to Run

1. Open the Quartus Prime project for **`TASK2/calculator.qpf`** targeting Cyclone V **`5CSXFC6D6F31C6`**.
2. Verify all required source files are included in the project:
   * `globals.vhd`, `oneshot.vhd`, `reg.vhd`
   * `keyboard.vhd`, `scancode_decoder.vhd`
   * `dec_shift_reg.vhd`, `bcd_to_7seg.vhd`, `dec8_to_7seg.vhd`, `dec16_to_7seg.vhd`
   * `arithmetic_unit.vhd`, `central_logic.vhd`, `calculator_top.vhd`
3. Confirm pin assignments in the `.qsf` file match the DE10-Standard board regarding [this pins-table](https://github.com/user-attachments/files/36292696/calculator.csv):
4. Run **Processing → Start Compilation** 
5. Connect a **PS/2 keyboard** to the DE10-Standard PS/2 port 
6. Open **Tools → Programmer**, click **Auto Detect** (select `5CSXFC6D6`), attach the generated `.sof` file, and click **Start**.


