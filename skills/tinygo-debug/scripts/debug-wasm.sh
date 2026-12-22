#!/usr/bin/env bash
set -uo pipefail

usage() {
	cat >&2 <<'EOF'
usage: debug-wasm.sh [-t seconds] prog.wasm lldb-command...

Runs prog.wasm in wasmtime with a debug server, connects lldb, and runs the
lldb commands in batch mode. Stops wasmtime when lldb exits.
Exits 1 if wasmtime has no debug server or lldb runs longer than -t seconds.
EOF
	exit 2
}

timeout=120
while getopts "t:" opt; do
	case $opt in
	t) timeout=$OPTARG ;;
	*) usage ;;
	esac
done
shift $((OPTIND - 1))
[ $# -ge 2 ] || usage
wasm=$1
shift

for tool in wasmtime lldb tinygo; do
	if ! command -v "$tool" >/dev/null; then
		echo "$tool not found in PATH" >&2
		exit 1
	fi
done
help=$(wasmtime run --help 2>/dev/null)
if ! grep -q -- --gdbstub <<<"$help"; then
	echo "wasmtime $(wasmtime --version) has no debug server, install wasmtime 52 or later" >&2
	exit 1
fi

log=$(mktemp)
wasmtime=""
lldb=""
# shellcheck disable=SC2329 # called by the EXIT trap
cleanup() {
	[ -n "$lldb" ] && kill "$lldb" 2>/dev/null
	[ -n "$wasmtime" ] && kill "$wasmtime" 2>/dev/null
	rm -f "$log"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# Port 0 lets wasmtime pick a free port and print it.
wasmtime run -g 0 "$wasm" 2>"$log" &
wasmtime=$!

addr=""
for _ in $(seq 50); do
	addr=$(sed -n 's/.*Debugger listening on \([^ ]*\).*/\1/p' "$log")
	[ -n "$addr" ] && break
	if ! kill -0 "$wasmtime" 2>/dev/null; then
		break
	fi
	sleep 0.2
done
if [ -z "$addr" ]; then
	echo "wasmtime did not start a debug server:" >&2
	cat "$log" >&2
	exit 1
fi

args=(-b -O "command script import $(tinygo env TINYGOROOT)/src/runtime/runtime_lldb.py"
	-o "process connect --plugin wasm connect://$addr")
for c in "$@"; do
	args+=(-o "$c")
done

lldb "${args[@]}" &
lldb=$!
(sleep "$timeout" && kill "$lldb") >/dev/null 2>&1 &
watchdog=$!
wait "$lldb"
status=$?
lldb=""
kill "$watchdog" 2>/dev/null
if [ "$status" -ge 128 ]; then
	echo "lldb did not finish in ${timeout}s" >&2
	exit 1
fi
exit "$status"
