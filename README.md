# Verilog UART Transmitter

A UART transmitter written in Verilog (8N1: 8 data bits, no parity, 1 stop bit), simulated with Icarus Verilog on EDA Playground.

## How it works

A finite state machine steps through the frame:

IDLE -> START -> DATA (8 bits) -> STOP -> IDLE

- **Baud counter:** `clk_cnt` counts clock cycles so each bit lasts exactly `CLKS_PER_BIT` clocks. For real hardware, `CLKS_PER_BIT = clock frequency / baud rate`. For example, a 50 MHz clock at 115200 baud gives about 434. The simulation uses 16 to keep the waveform short.
- **Shift register:** the byte is copied into `shreg` when `send` is pulsed, and shifted right after each bit, so data leaves LSB first.
- **busy:** HIGH while a frame is in progress. `send` is only accepted in IDLE.

## Frame format

idle (1) | start (0) | D0 D1 D2 D3 D4 D5 D6 D7 | stop (1) | idle (1)

## Ports

| Port | Direction | Description |
|---|---|---|
| clk | input | system clock |
| rst_n | input | active-low reset |
| send | input | pulse for one clock to start sending |
| data_in[7:0] | input | byte to transmit |
| tx | output | serial output (idles HIGH) |
| busy | output | HIGH while transmitting |

## Simulation result

The testbench sends 0x41 and then 0x55.

![UART waveform](docs/uart_waveform.png)

- `shreg` shifts right once per bit (0x41 = 01000001 -> 00100000 -> ...), and the lowest bit goes out on `tx`.
- 0x41 appears on `tx` as 1 0 0 0 0 0 1 0 (LSB first) between the start and stop bits.
- 0x55 appears as the alternating pattern 1 0 1 0 1 0 1 0.

## Files

- `src/uart_tx.v` : the design
- `tb/uart_tx_tb.v` : the testbench

## Run it

Paste `src/uart_tx.v` and `tb/uart_tx_tb.v` into EDA Playground (simulator: Icarus Verilog, tick "Open EPWave after run") and click Run.

## Limitations

- Transmitter only. There is no receiver.
- No parity bit, and the format is fixed at 8N1.
- A `send` pulse while `busy` is HIGH is ignored.

## Related

I used UART from the firmware side in my esp8266-motor-control project, where a NodeMCU takes speed commands over its serial port.