#!/bin/bash
# One-click FX30 open-gate apply (4K, PAL or NTSC, firmware 6.01), made for this Mac.
# It waits for the camera on USB, answers the kit's two prompts (version 6.01, YES) itself and runs the
# normal apply without the movie check. The kit's own read-only check still runs first and nothing is
# written unless it says VERDICT READY. Pass --dry-run to see the plan without sending anything.
# --from-app (first argument): started by "FX30 Open Gate.app", which already showed the checklist.
cd "$(dirname "$0")" || exit 1

FROM_APP=0
if [ "$1" = "--from-app" ]; then FROM_APP=1; shift; fi

if [ $FROM_APP -eq 0 ]; then
  cat <<'EOF'
FX30 quick apply. Before you go on:
  - camera on 6.01, File Format XAVC S 4K at 25p (24p on an NTSC camera), S&Q and Proxy off
  - a still mode (P / A / S / M), and the battery pulled for 10 s since the camera was last in Movie
  - USB Connection Mode: Mass Storage
EOF
  read -r -p "Press Return to apply (Ctrl+C to cancel). "
else
  echo "FX30 Open Gate: applying open gate. Type your Mac password when asked (it doesn't show as you type) and press Return."
  echo "Leave the USB cable in and the camera on until this says it is finished."
  echo
fi

camera_present() {
  # The same I/O Registry query the kit uses; the camera in Mass Storage names itself ILME-FX30.
  ioreg -r -c IOUSBHostDevice -l -w0 2>/dev/null | grep -q 'ILME-FX30'
}

if [[ " $* " != *" --dry-run "* ]]; then
  if ! camera_present; then
    echo "Waiting for the FX30 on USB (plug it in, camera switched on)..."
    until camera_present; do sleep 2; done
  fi
  echo "Camera found."
fi

# The kit asks for the firmware version, then for YES. Its own check confirms the version on the camera.
OUT="$(mktemp -t fx30_quick_apply)"
printf '6.01\nYES\n' | ./run.sh apply apply "$@" 2>&1 | tee "$OUT"
status=${PIPESTATUS[1]}
# The kit prints this line only when its check and every step passed.
grep -q 'steps passed (apply)' "$OUT" && passed=1 || passed=0
rm -f "$OUT"

echo
echo "=============================================================================="
if [[ " $* " == *" --dry-run "* ]]; then
  echo "Dry run only: nothing was sent to the camera."
elif [ $status -eq 0 ] && [ $passed -eq 1 ]; then
  cat <<'EOF'
OPEN GATE IS ON.
  1. Unplug the USB cable.
  2. Press MODE and choose Movie: the rear screen shows the whole 3:2 picture
     (if it shows 16:9 with a bar at the bottom, open and close MENU once).
  3. Record in XAVC S 4K at 25p only (24p on NTSC). No XAVC HS 4:2:2, 30p, 50p/60p, S&Q or Proxy.
  Don't play clips back on the camera: check them on a computer.
  Don't switch the camera off. After any power-off, battery out for 10 seconds and apply again.
  To go back to stock: battery out for 10 seconds.
EOF
else
  [ $status -eq 0 ] && status=3
  echo "OPEN GATE WAS NOT APPLIED (exit $status). Read the lines above; nothing is written unless the check said READY."
  echo "Take the battery out for 10 seconds before you try again."
fi
read -r -p "Press Return to close this window. " </dev/tty
exit $status
