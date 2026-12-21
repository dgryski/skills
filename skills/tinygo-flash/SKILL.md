---
name: tinygo-flash
description: Flash a TinyGo program to a board, read its serial output, and fix serial port access problems. Use when the user wants to run a program on real hardware or when flashing or the monitor fails.
license: BSD-3-Clause
compatibility: The scripts need bash. capture-serial.sh runs on Linux and macOS. doctor-serial.sh runs on Linux only.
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

## Read serial output without a terminal

`tinygo monitor` and `-monitor` need a terminal. If you run commands without one, flash first and then read the port with the capture script.

```sh
tinygo flash -target=<target> -port=<port> .
scripts/capture-serial.sh -t 60 -e '^done$' <port>
```

The script waits for the port to come back after the board resets, and stops at the first line that matches `-e`. It exits 1 on timeout. Use `-b <baud>` if the program does not use 115200.

## Programs whose output a script reads

The port comes back at an unknown time after flashing, so output printed right after startup can be lost. Do not sleep and then print once. Do one of these instead.

- Wait for a byte from serial before starting.
- Loop forever and print `start`, the results, then `end`. Capture one complete block.

```go
for {
	println("start")
	println("run step1")
	step1()
	println("run step2")
	step2()
	println("end")
}
```

```sh
scripts/capture-serial.sh -t 120 -s '^start$' -e '^end$' <port>
```

With `-s`, the block goes to stdout and every line also goes to stderr as it arrives. Print the name of each step before it runs, so a hang shows where it stopped.

## When flashing fails

Run the doctor script. It only reads and reports.

```sh
scripts/doctor-serial.sh
```

It reports what to change. Do not change groups, udev rules, or other system settings yourself. Show the user the commands and let them run them.

## Boards with a bootloader

Some boards, like the Raspberry Pi Pico, need to be put in bootloader mode first. The `tinygo-boards` reference for the board has the steps.
