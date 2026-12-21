#!/usr/bin/env bash
set -uo pipefail

os=$(uname -s)
problems=0

case $os in
Linux) patterns="/dev/ttyACM* /dev/ttyUSB*" ;;
Darwin) patterns="/dev/cu.usbmodem* /dev/cu.usbserial* /dev/cu.wchusbserial* /dev/cu.SLAB_USBtoUART*" ;;
*)
	echo "this script supports Linux and macOS only" >&2
	exit 1
	;;
esac

users_of() {
	if command -v lsof >/dev/null; then
		lsof -t "$1" 2>/dev/null
	elif command -v fuser >/dev/null; then
		fuser "$1" 2>/dev/null
	fi
}

echo "serial ports:"
# shellcheck disable=SC2086
ports=$(ls $patterns 2>/dev/null || true)
if [ -z "$ports" ]; then
	echo "  none found. Check the cable carries data and the board is powered."
	if [ "$os" = Linux ] && systemctl is-active --quiet brltty 2>/dev/null; then
		echo "  brltty is running and can take USB serial adapters like the CH340."
		echo "  fix: sudo apt remove brltty"
	fi
	problems=1
fi

for p in $ports; do
	if [ "$os" = Linux ]; then
		group=$(stat -c %G "$p")
	else
		group=$(stat -f %Sg "$p")
	fi
	if [ -r "$p" ] && [ -w "$p" ]; then
		echo "  $p ok (group $group)"
	else
		echo "  $p not accessible (group $group)"
		if [ "$os" = Linux ]; then
			echo "  fix: sudo usermod -aG $group $USER   then log out and back in"
		else
			echo "  fix: sudo dseditgroup -o edit -a $USER -t user $group   then log out and back in"
		fi
		problems=1
	fi
	for pid in $(users_of "$p"); do
		echo "  $p is open in process $pid ($(basename "$(ps -o comm= -p "$pid")")). Close it before flashing."
		problems=1
	done
done

if [ "$os" = Linux ] && systemctl is-active --quiet ModemManager 2>/dev/null; then
	echo "warning: ModemManager is running. It can open new ttyACM ports and break flashing."
	echo "  fix: sudo systemctl disable --now ModemManager"
fi

if command -v tinygo >/dev/null; then
	echo "tinygo: $(tinygo version)"
else
	echo "tinygo: not found. Use the tinygo-install skill."
	problems=1
fi

exit $problems
