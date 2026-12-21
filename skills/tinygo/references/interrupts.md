# Interrupts

An interrupt handler stops the main program at any point. It must finish fast and must not touch anything that can block.

## Rules for handlers

- No heap allocations.
- No blocking. No channel operations, mutex locks, `time.Sleep`, or prints.
- Keep the work small. Set a flag or copy a value, then handle it in the main loop.
- Share state with the main program through `sync/atomic` or `runtime/volatile`.

## Pin interrupts

This example uses pin GP15 on a pico. Use the `tinygo-boards` skill to pick a pin for other boards.

```go
var pressed atomic.Bool

func main() {
	btn := machine.GP15
	btn.Configure(machine.PinConfig{Mode: machine.PinInputPullup})
	btn.SetInterrupt(machine.PinFalling, func(machine.Pin) {
		pressed.Store(true)
	})
	for {
		if pressed.Swap(false) {
			println("pressed")
		}
		time.Sleep(10 * time.Millisecond)
	}
}
```

## Peripheral interrupts

Use `runtime/interrupt`. The IRQ number must be a constant.

```go
interrupt.New(irqNumber, handler).Enable()
```

Source: `src/runtime/interrupt` in https://github.com/tinygo-org/tinygo
