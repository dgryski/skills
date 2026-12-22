---
name: tinygo-debug
description: Debug a TinyGo program with lldb or gdb on Linux, macOS, WebAssembly, or QEMU. Use when the user wants breakpoints, a backtrace, or the values of variables in a TinyGo program.
license: BSD-3-Clause
compatibility: Needs a TinyGo 0.46 dev build. Needs lldb or gdb, and wasmtime 52 or later for WebAssembly.
metadata:
  tinygo-version: "0.46.0-dev"
---

# Debug a TinyGo program

`tinygo lldb` and `tinygo gdb` open an interactive debugger. If you run commands without a terminal, use the batch commands below. They run a list of debugger commands and exit.

## Build for debugging

- Build with `-opt=1`. At the default level and at `-opt=0`, many locals show as `<variable not available>`.
- String, slice, map, and interface globals only have debug info at `-opt=0`. If the debugger cannot find a global, build again with `-opt=0` to read it.
- Function names include the package path, like `main.scale` or `example.com/proj/internal/app.Run`. A breakpoint on `scale` does not resolve.
- Breakpoints on a line use the file name, like `main.go:15`.
- At the first line of a function, arguments can show wrong values, like an empty slice. Check values at a later line before you trust them.

The debugger scripts in TinyGo show slices, strings, maps, and interfaces as Go values. Load them as the commands below do.

## macOS

```sh
tinygo build -g -opt=1 -o prog .
lldb -b -O "command script import $(tinygo env TINYGOROOT)/src/runtime/runtime_lldb.py" \
  -o "b main.scale" -o run -o bt -o "frame variable" -o kill ./prog
```

`-g` writes `prog.dSYM` next to the binary. Keep it there. lldb reads the debug info from it.

## Linux

Linux keeps the debug info in the binary, so do not add `-g`.

```sh
tinygo build -opt=1 -o prog .
gdb -batch -ex "source $(tinygo env TINYGOROOT)/src/runtime/runtime-gdb.py" \
  -ex "break main.scale" -ex run -ex bt -ex "info locals" -ex "info args" ./prog
```

## WebAssembly

The script runs the program in wasmtime with a debug server, connects lldb, and runs each argument as an lldb command. It stops wasmtime when lldb exits. gdb cannot debug WebAssembly.

```sh
tinygo build -target=wasip1 -opt=1 -scheduler=none -o prog.wasm .
scripts/debug-wasm.sh prog.wasm "b main.scale" continue bt "frame variable"
```

`-scheduler=none` keeps globals readable. The default scheduler moves code in a way that breaks them. Use `-t <seconds>` to change the 120 second limit.

## QEMU

`tinygo gdb` starts QEMU with a debug server and reads gdb commands from stdin.

```sh
printf 'break main.scale\ncontinue\nbt\ninfo locals\nkill\nquit\n' | tinygo gdb -target=cortex-m-qemu -opt=1 .
```

Use `riscv-qemu` for RISC-V. This needs `qemu-system-arm` or `qemu-system-riscv32`, and `arm-none-eabi-gdb` or `gdb-multiarch`.

Do not pipe commands into `tinygo lldb` or `tinygo gdb` for a native program. The program reads stdin and takes the commands.

## Commands

| Task | lldb | gdb |
|------|------|-----|
| Break on a function | `b main.scale` | `break main.scale` |
| Break on a line | `b main.go:15` | `break main.go:15` |
| Backtrace | `bt` | `bt` |
| Locals and arguments | `frame variable` | `info locals` and `info args` |
| One field or element | `frame variable pts[1]` | `print pts.ptr[1]` |
| A global | `target variable -r '^main\.counts$'` | `print 'main.counts'` |

In gdb, index a slice through its `ptr` field. lldb cannot evaluate Go expressions, so `p` and `expression` fail. Use `frame variable` and `target variable`. lldb reads a dot in a name as a field, so look up globals with `-r` and a regular expression. In batch mode lldb stops at the first command that fails, so later commands do not run.
