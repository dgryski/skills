---
name: tinygo-wasm
description: Build WebAssembly with TinyGo for the browser or for WASI runtimes like wasmtime, and export functions to the host. Use when the target is wasm, wasip1, or wasip2.
license: BSD-3-Clause
---

# WebAssembly

## Pick the target

| Runs in | Target |
|---------|--------|
| Browser | `wasm` |
| WASI preview 1 runtime | `wasip1` |
| WASI preview 2 component | `wasip2` |

## Browser

```sh
tinygo build -target=wasm -o main.wasm .
cp "$(tinygo env TINYGOROOT)/targets/wasm_exec.js" .
```

Use the `wasm_exec.js` from TinyGo, not the one from Go. They are not the same.

## WASI

```sh
tinygo build -target=wasip1 -o main.wasm .
wasmtime main.wasm
```

## Export a function

```go
//go:wasmexport add
func add(a, b int32) int32 {
	return a + b
}
```

TODO: imports, memory sharing with the host, size tips.

Docs: https://tinygo.org/docs/guides/webassembly/
