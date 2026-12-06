On my machine after a wheelbase power-up the Simucube answers "Block Load Full" to the kernel's first
PID effect request, so hid-pidff gives up and the base shows up without force 
feedback. Re-probing the device afterwards works. This script does exactly that:
if the device is bound to hid-generic and has no EV_FF capability, unbind it,
wait, and bind it again (up to $TRIES times).

What it does

When a Simucube 2 Sport HID interface appears, udev starts simucube-rebind@<id>.service. That runs the 
script simucube-rebind with the device ID (for example 0003:16D0:0D61.0019). The script does the following:

- It waits up to about 10 s for the first probe to finish.
- If the device isn't bound to hid-generic, it leaves it alone. That means it steps aside automatically
  if you later get a kernel patch or hid-universal-pidff support.
- If the input node already has the force-feedback capability, it does nothing. A USB replug, where your
  probe works first time, falls under this.
- Otherwise it unbinds, sleeps 1 s, binds, and sleeps 1 s again, then re-checks. It tries up to 3 times,
  and every step is logged.

A rebind doesn't generate a new udev add event (the device ID kept its number across your manual rebinds),
so the rule can't trigger itself in a loop. The force-feedback check and the 3-try limit are extra guards.

Installing it:
download the files into a folder e.g. simucube-rebind
run script with 
sudo sh install.sh

This will put accommodating files/script in /usr/local/sbin, the unit in /etc/systemd/system, and the rule in 
/etc/udev/rules.d/72-simucube-rebind.rules. Then power-cycle the base and check the result:

journalctl -t simucube-rebind -b
grep -A12 -i simucube /proc/bus/input/devices | grep -E 'EV='   # should end in 20001b

If the journal is empty, the rule probably didn't match. Check that 
udevadm info -q property -p /sys/bus/hid/devices/<id> | grep HID_ID prints 0003:000016D0:00000D61.

Two caveats:

The rule only covers the Sport. For the Pro or Ultimate, add the product ID to the rule (00000D60 or 00000D5F), 
as the comment in the file says. If a game or Steam has the device open at the moment of rebinding, it will 
lose it. That shouldn't happen at plug-in time, but a rebind in the middle of a session would drop the wheel.

I've tested the script and after rebind I can open Simucube tuner in wine to enable high-torque mode, once 
that is done the tuner software can be closed.
