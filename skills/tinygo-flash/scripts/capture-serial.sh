#!/usr/bin/env bash
set -uo pipefail

usage() {
	cat >&2 <<'EOF'
usage: capture-serial.sh [-b baud] [-t seconds] [-s start-regex] -e end-regex port

Reads the port until a line matches end-regex. Exits 0 on a match, 1 on timeout.
With -s, prints one complete block from start-regex to end-regex.
With -s, all lines also go to stderr as they arrive.
Waits for the port to appear, and reopens it if the board resets.
Exits 3 if the port stays unreadable.
EOF
	exit 2
}

baud=115200
timeout=60
start=""
end=""
while getopts "b:t:s:e:" opt; do
	case $opt in
	b) baud=$OPTARG ;;
	t) timeout=$OPTARG ;;
	s) start=$OPTARG ;;
	e) end=$OPTARG ;;
	*) usage ;;
	esac
done
shift $((OPTIND - 1))
[ $# -eq 1 ] && [ -n "$end" ] || usage
port=$1

read_port() {
	denied=0
	while :; do
		if [ -e "$port" ] && [ ! -r "$port" ]; then
			# udev sets the group just after the node appears, so allow a short delay.
			denied=$((denied + 1))
			if [ "$denied" -ge 4 ]; then
				echo "cannot read $port: permission denied" >&2
				exit 3
			fi
		elif [ -e "$port" ] &&
			(stty "$baud" raw -echo 2>/dev/null &&
				CAPTURE_START=$start CAPTURE_END=$end exec awk '
				BEGIN { start = ENVIRON["CAPTURE_START"]; end = ENVIRON["CAPTURE_END"] }
				{ sub(/\r$/, "") }
				start == "" { print; fflush(); if ($0 ~ end) { found = 1; exit } next }
				{ print > "/dev/fd/3"; fflush("/dev/fd/3") }
				$0 ~ start { n = 0; inblock = 1 }
				inblock { block[++n] = $0 }
				inblock && $0 ~ end { for (i = 1; i <= n; i++) print block[i]; found = 1; exit }
				END { exit !found }
			') <"$port" 2>/dev/null; then
			exit 0
		else
			denied=0
		fi
		sleep 0.5
	done
}

exec 3>&2
# The reader and watchdog get their own process groups, so kill both on exit.
set -m
read_port &
reader=$!
(sleep "$timeout" && kill -- -"$reader" 2>/dev/null) &
watchdog=$!
trap 'kill -- -"$reader" -"$watchdog" 2>/dev/null' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

wait "$reader" 2>/dev/null
status=$?
case $status in
0) exit 0 ;;
3) exit 3 ;;
esac
echo "timeout after ${timeout}s waiting for /$end/ on $port" >&2
exit 1
