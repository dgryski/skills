---
name: tinygo-new-project
description: Create a new TinyGo project with go.mod, an AGENTS.md, and a layout where the logic can be tested on the host. Use when the user wants to start a new TinyGo program for a board.
license: BSD-3-Clause
---

# New TinyGo project

## Steps

1. Find the target name for the board. Use the `tinygo-boards` skill, or run `tinygo targets`.
2. Create the project.

```sh
mkdir <project> && cd <project>
go mod init <module>
mkdir -p internal/app
```

3. Copy [main.go.tmpl](assets/main.go.tmpl) to `main.go`.
4. Copy [AGENTS.md.tmpl](assets/AGENTS.md.tmpl) to `AGENTS.md`. Replace `{{TARGET}}` with the target name and `{{MODULE}}` with the module path.
5. Build it: `tinygo build -target=<target> .`

## Layout

```
<project>/
  go.mod
  AGENTS.md
  main.go          wires up hardware, imports machine
  internal/app/    logic only, no machine import, tested with go test
```

Code in `internal/app` takes interfaces, not `machine` types. This lets `go test ./internal/...` run on the host without a board.
