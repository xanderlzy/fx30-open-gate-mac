# Findings

Test of [ArcaneLantern/fx30-open-gate-test](https://github.com/ArcaneLantern/fx30-open-gate-test) at commit `603508e` (kit v2, 4K open gate) on one camera, and why this Mac app runs the apply in Terminal. 2026-11-30.

## Setup

- Sony FX30 (ILME-FX30), firmware 6.01, **PAL**. Rear panel type 2 (4:3).
- MacBook Pro, Apple Silicon, macOS 27.2. The kit's own Python 3.9 environment (pyusb 1.3.1, libusb-package 1.0.30.1).

## 1. Open gate on the FX30 (kit v2, macOS)

| Step | Result |
|---|---|
| Stock baseline dump in Movie | VERDICT READY. Sensor programmed for 3348 rows from row 406, stored records AGREE. Stored records are the PAL variant. |
| `open_gate_apply --movie-check` | Check READY, then L5 (sensor), L16 (output size), L19 (encoder + MP4 headers), S16 (screen): all DONE, **in one USB connection** |
| Movie check after the apply | Sensor programmed for **3968 rows from row 94**; stored records AGREE. Screen step applied (3:2, De-Squeeze ratios for 3:2). 0 problem lines. |
| Recorded clips (3) | **3840 × 2560, 3:2**, H.264 High 4:2:2, 10-bit, 25p, 127–134 Mbps. Lengths 3–33 s. |
| Picture | Image runs to the bottom edge: the last 64 rows average luma ≈ 70 (no black band). Chroma stays near neutral over the whole height (no shift to blue). Proportions correct. |
| Stock clip before the apply | 3840 × 2160, 16:9, same codec settings |

New compared to the kit's README at that commit:

- The **one-connection apply** ran on an FX30 (the README listed it as run only on an A7 IV and an FX2).
- The **macOS kit** ran with an FX30 (listed as not yet run with one).
- **XAVC S 4K 4:2:2 10-bit** at 25p recorded fine; the restart testers report is with XAVC HS 4:2:2.
- The XML sidecar still says 3840 × 2160 (16:9), as the kit warns; the MP4 headers say 3840 × 2560.

## 2. macOS 27.2: only Terminal's processes can take over the camera's USB connection

The kit's apply ran fine from Terminal (`sudo`), but failed every time from a Mac app that got admin rights through the standard password dialog (`do shell script … with administrator privileges`):

```
macOS let go of the camera
...
libusb: error [darwin_claim_interface] IOCreatePlugInInterfaceForService: out of resources
usb.core.USBError: [Errno None] Other error
```

The failure happens **before anything is sent to the camera** (before service mode).

A minimal test (find the camera in Mass Storage, `detach_kernel_driver(0)`, `claim_interface(0)`, release; no command sent) was run as root in each context, with `LIBUSB_DEBUG=4`, after waiting for the card to mount:

| How the test process was started | From the app (password dialog) | From Terminal (`sudo`) |
|---|---|---|
| Directly (storage driver attached in both) | **Failed**: detach returns without detaching; claim "out of resources" | **Claim OK** |
| `launchctl asuser <uid>` | Failed | Claim OK |
| One-off system launchd job (parent: launchd) | Failed | **Failed** |

Observations:

- Root alone doesn't decide it: a root launchd job fails even when Terminal starts it.
- Running in the user's login session (`launchctl asuser`) doesn't help the app.
- What differs is the process macOS attributes the work to (its *responsible* app): processes attributed to Terminal succeed; ones attributed to the app or to launchd don't.
- A non-root process started from another GUI app saw **no USB devices at all** through libusb, while `ioreg` listed the camera.
- libusb logs `no capture entitlements` in every case; capturing a device normally needs root or the `com.apple.vm.device-access` entitlement.

This suggests macOS 27.2 limits USB device access per app. We didn't find a setting for it in Privacy & Security; the exact rule isn't confirmed.

**What the app does about it:** it shows the checklist and checks the camera, then opens the apply in a Terminal window (`open -a Terminal app_apply.command`), where it works. The kit's own desktop window (`desktop/open_gate_window.py`) would likely hit the same limit on macOS 27.
