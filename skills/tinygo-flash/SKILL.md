---
name: tinygo-flash
description: Flash a TinyGo program to a board, read its serial output, and fix serial port access problems. Use when the user wants to run a program on real hardware or when flashing or the monitor fails.
license: BSD-3-Clause
compatibility: The doctor script supports Linux only.
---

# Flash a board

Ask the user before you flash. Flashing replaces the program on the board.

## Flash and monitor

```sh
tinygo flash -target=<target> -monitor .
```

List serial ports with `tinygo ports`. Pick one with `-port=<port>`.

Open only the monitor:

```sh
tinygo monitor -target=<target>
```

## When flashing fails

Run the doctor script. It only reads and reports.

```sh
scripts/doctor-serial.sh
```

It reports what to change. Do not change groups, udev rules, or other system settings yourself. Show the user the commands and let them run them.

## Boards with a bootloader

Some boards, like the Raspberry Pi Pico, need to be put in bootloader mode first. The `tinygo-boards` reference for the board has the steps.
