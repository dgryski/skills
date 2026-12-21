# Memory and allocations

Microcontrollers have little RAM and a simple garbage collector. Every heap allocation costs time and can fragment memory.

## Find allocations

```sh
tinygo build -target=<target> -print-allocs='^(main\.|<module>)' .
```

The value is a regex matched against function names like `main.main` or `example.com/proj/internal/app.Run`. Replace `<module>` with the module path from `go.mod`. Do not use `.`, it also matches the runtime.

Each line names a file, line, and the reason the value escapes to the heap. An empty result means no heap allocations in your code.

## Common causes

- `new`, `&T{}`, or `make` where the value escapes the function
- `make` with a size that is not a constant
- `append` that grows past the capacity
- String concatenation and `string(bytes)` conversions
- `fmt` functions
- Closures that capture variables and outlive the function
- Storing a non-pointer value larger than a pointer in an interface

## Fixes

- Allocate buffers once at startup and reuse them.
- Use fixed size arrays instead of slices where the size is known.
- Use `strconv.AppendInt` and similar into a reused buffer instead of `fmt.Sprintf`.
- Pass buffers in as arguments instead of returning new slices.

## Garbage collector options

Choose with `-gc=<option>`. The default depends on the target.

| Option | Use |
|--------|-----|
| `conservative` | Default on most targets |
| `precise` | Fewer false positives, more overhead |
| `leaking` | Never frees. Only for programs that allocate at startup |
| `none` | Build fails on any heap allocation |

Docs: https://tinygo.org/docs/concepts/compiler-internals/heap-allocation/
