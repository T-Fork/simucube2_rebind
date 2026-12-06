#!/bin/sh
set -e
cd "$(dirname "$0")"
install -Dm755 simucube-rebind           /usr/local/sbin/simucube-rebind
install -Dm644 simucube-rebind@.service  /etc/systemd/system/simucube-rebind@.service
install -Dm644 72-simucube-rebind.rules  /etc/udev/rules.d/72-simucube-rebind.rules
systemctl daemon-reload
udevadm control --reload-rules
echo "installed. Power-cycle the base to test; check: journalctl -t simucube-rebind -b"
