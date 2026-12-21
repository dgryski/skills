#!/usr/bin/env bash
set -uo pipefail

if [ "$(uname -s)" != "Linux" ]; then
	echo "this script supports Linux only" >&2
	exit 1
fi

problems=0

echo "serial ports:"
ports=$(ls /dev/ttyACM* /dev/ttyUSB* 2>/dev/null || true)
if [ -z "$ports" ]; then
	echo "  none found. Check the cable carries data and the board is powered."
	problems=1
fi

for p in $ports; do
	group=$(stat -c %G "$p")
	if [ -r "$p" ] && [ -w "$p" ]; then
		echo "  $p ok (group $group)"
	else
		echo "  $p not accessible (group $group)"
		echo "  fix: sudo usermod -aG $group $USER   then log out and back in"
		problems=1
	fi
done

if command -v tinygo >/dev/null; then
	echo "tinygo: $(tinygo version)"
else
	echo "tinygo: not found. Use the tinygo-install skill."
	problems=1
fi

exit $problems
