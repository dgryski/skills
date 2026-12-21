---
name: tinygo-boards
description: Look up the TinyGo target name, pins, LED, I2C, SPI, UART, and flash method for a specific board. Use when code uses board pins or peripherals, or when choosing the -target flag.
license: BSD-3-Clause
metadata:
  tinygo-version: "TODO"
---

# Boards

## Find the board

1. Find the target name: `tinygo targets | grep -i <name>`
2. Open `references/<target>.md` for that board. Open only the one you need.

Examples: [pico](references/pico.md), [xiao-esp32c3](references/xiao-esp32c3.md)

## Board not in references

Run:

```sh
tinygo info -target=<target>
```

Then read the board file in the TinyGo source: `src/machine/board_<name>.go`. Find it with `$(tinygo env TINYGOROOT)/src/machine/`.

The reference files are generated for the TinyGo version in this skill's metadata. If the installed version differs, trust the TinyGo source.
