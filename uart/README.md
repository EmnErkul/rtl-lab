# UART

A VHDL UART with an 8-bit, LSB-first data field and no parity. The top level
sends the message `"emin "` in a loop over `TX_o`.

- [rtl/](rtl/) contains the cores and the top level.
- [tb/](tb/) contains the testbenches.
- [ip/](ip/) contains the clocking wizard configuration (`clk_wiz_0`, Zynq-7020,
  100 MHz in, 100 MHz out).
- [examples/](examples/) contains the switch/button wrapper and its debounce
  block from the first transmitter revision. They do not match the current
  transmitter ports.

## Modules

| File | Entity | Role |
| --- | --- | --- |
| `rtl/transmitter.vhd` | `transmitter` | Serializes `DIN_i` on `TX_o` |
| `rtl/reciever.vhd` | `reciever` | Samples `RX_i` mid-bit and assembles `DOUT_o` |
| `rtl/messageGenerator.vhd` | `messageGenerator` | Feeds the message to the transmitter, one byte per frame |
| `rtl/resetController.vhd` | `resetController` | Passes `RST_i` through two flip-flops on the generated clock |
| `rtl/uart_top.vhd` | `uart_top` | `clk_wiz_0` → `resetController` → `messageGenerator` → `transmitter` |

## Interface

All resets are synchronous and active high.

**Transmitter.** Pulse `TX_START_i` for one clock while `BUSY_o` is low to
latch `DIN_i`. `TX_o` idles high. `BUSY_o` rises on the same edge the start bit
begins and falls on the same edge `TX_DONE_TICK_o` pulses, at the end of the
stop bits. `BUSY_o` is high during reset. `STOPBIT_C` sets the number of stop
bits. The bit time is `CLKFREQ_C / BAUDRATE_C` clocks, using integer truncation.

**Receiver.** Read `DOUT_o` when `RX_DONE_TICK_o` pulses at the end of the stop
bit.

**Top level.** `uart_top` uses one stop bit. `CLKFREQ_C` must match the
`clk_wiz_0` output frequency. The reset controller does not use the clocking
wizard's `locked` output yet, so the board needs a reset press after power-up.

## Simulation

Add `rtl/`, the testbench and `ip/clk_wiz_0/clk_wiz_0.xci` to a Vivado project,
set the testbench as the simulation top and run `run all`. Each testbench ends
with `SIM DONE` at severity failure.

| Testbench | Checks | Status |
| --- | --- | --- |
| `tb_transmitter` | Decodes `TX_o` mid-bit and asserts the start bit and the data byte for `0x51` and `0xA3` | Passes with 1 and 2 stop bits |
| `tb_uart_top` | Decodes `TX_o` from the full top level, asserts start, stop and data against `"emin "`, reports the byte and error counts, times out after 50 µs | Passes, 10 bytes, 0 errors |
| `tb_reciever` | Waveform only | Out of date: does not match the current `reciever` ports |

Both passing testbenches were checked by breaking the expected data: the
checkers reported every mismatched byte. `BUSY_o` and `TX_DONE_TICK_o` timing
was verified from a signal trace, not by assertions.
