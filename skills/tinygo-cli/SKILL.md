---
name: tinygo-cli
description: Build small native command line programs for Linux, macOS, or Windows with TinyGo. Use when the user wants a smaller binary than the standard Go toolchain makes, without a microcontroller or WebAssembly target.
license: BSD-3-Clause
---

# Native command line programs

Without `-target`, TinyGo builds for the host.

```sh
tinygo build -o app .
```

## Smaller binaries

```sh
tinygo build -o app -opt=z -no-debug .
```

Check the size with `-size=short`.

## Limits

- Check the stdlib support reference in the `tinygo` skill for every package you import.
- `reflect` support is partial. Packages that depend on it, like `encoding/json`, may fail or behave differently.

TODO: cross compiling, cgo.
