# FX30 Open Gate for Mac

A one-button Mac app that turns on **4K open gate** on a **Sony FX30 (ILME-FX30) with firmware 6.01**: it records the 3:2 area of the sensor as a **3840 × 2560** file instead of the stock 3840 × 2160.

> **Unofficial and at your own risk.** This is not made or supported by Sony. It writes into the camera's running memory (never its firmware or settings), and taking the battery out returns the camera to stock. Using it may affect your warranty.

**All of the open-gate work is by [ArcaneLantern/fx30-open-gate-test](https://github.com/ArcaneLantern/fx30-open-gate-test)** (GPL-3.0). This app is only a Mac wrapper around that kit, pinned to the commit we tested (`603508e`). Read the kit's README for how it works and what other testers have reported.

## What you need

- A Sony **FX30 on firmware 6.01** (MENU → Setup → Setup Option → Version). Any other version: stop. The kit's check refuses it, and it can't be downgraded.
- A Mac. Tested on **macOS 27.2 on Apple Silicon**; other versions are untested.
- **Python 3.9 or later**. If you don't have it, the app tells you. macOS offers to install it (Command Line Tools), or get it from [python.org](https://www.python.org/downloads/macos/).
- A USB-C **data** cable (some only charge) and a charged battery.
- An internet connection the first time you open the app.

## Download and first launch

1. Download **`FX30-Open-Gate-mac.zip`** from [Releases](../../releases) and double-click it to unzip.
2. Drag **FX30 Open Gate** to your Applications folder.
3. Open it. macOS says it can't verify the developer: the app isn't signed with an Apple Developer ID. Click **Done**, then go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway** next to FX30 Open Gate. You only do this once.
4. Click **Set Up**. The app copies the kit to `~/Library/Application Support/FX30 Open Gate/` and installs its Python tools (about a minute, once).

## Turning on open gate

Do this **every time you switch the camera on**: the change lives in the camera's memory.

1. **On the camera:**
   - USB Connection Mode: **Mass Storage**.
   - File Format **XAVC S 4K** at **24p** (NTSC) or **25p** (PAL). S&Q, Proxy Recording and De-Squeeze Display off.
   - Press **MODE** and choose a stills mode (**P, A, S or M**).
   - **Take the battery out for 10 seconds**, put it back and switch on. Don't go to Movie.
2. Connect the camera to the Mac and open **FX30 Open Gate**. Read the checklist and click **Apply Open Gate**.
3. Click **Open Terminal**. A Terminal window runs the apply:
   - Type your **Mac password** when it asks (nothing shows as you type) and press Return. It's needed to take the camera over from macOS's USB driver.
   - Leave the cable in and the camera on. It takes about a minute.
   - The kit first runs a **read-only check** and writes nothing unless it says READY.
4. When it says **OPEN GATE IS ON**, unplug, press MODE and choose **Movie**. The rear screen shows the whole 3:2 picture with thin black bars (the screen is 4:3). If it shows 16:9 with a bar at the bottom, open and close MENU once.

**Why Terminal?** On macOS 27.2, only programs started from Terminal were allowed to take over the camera's USB connection; the same apply failed from inside the app, even with admin rights. See [FINDINGS.md](FINDINGS.md).

## While open gate is on

- **Record XAVC S 4K at 24p (NTSC) or 25p (PAL) only.** Our test clips were XAVC S 4K 4:2:2 10-bit at 25p.
- **Don't use** XAVC HS 4:2:2 10-bit (testers report it restarts the camera), 30p, 24.00p on PAL, 50p/60p/120p, S&Q or Proxy Recording.
- **Don't play clips back on the camera.** It can show "Unable to display" or freeze until you take the battery out. Check clips on a computer.
- **Don't switch the camera off.** After any power-off, take the battery out for 10 seconds and run the app again; otherwise you can get a 16:9 picture in a taller file.
- Autofocus works in the 16:9 middle; testers found the top and bottom strips aren't focus areas.
- De-Squeeze Display is set up for the 3:2 picture (1.3x shows 1.95:1, 2.0x shows 3:1).
- The MP4 says 3840 × 2560, so editors open it at 3:2. Sony's XML sidecar still says 3840 × 2160; ignore it.

**To go back to stock:** take the battery out for 10 seconds.

## If it says NOT APPLIED

- Read the lines above it in Terminal. Nothing is written unless the check said READY, and a failed step undoes its own writes.
- Take the battery out for 10 seconds, follow the camera checklist again and retry.
- **"Not 6.01" / NOT READY:** the camera isn't on firmware 6.01 or isn't an FX30.
- **The camera doesn't show up:** check USB Connection Mode is Mass Storage, the camera is on, and the cable carries data. Plug straight into the Mac, not a hub.
- **If the camera restarts or stops:** take the battery out. Report it with the session folder from `~/Library/Application Support/FX30 Open Gate/kit-…/windows/camera_private/`.

## What has been tested

One FX30 (PAL, firmware 6.01) on macOS 27.2, Apple Silicon, on 2026-11-30:

- The kit's check: READY. All four apply steps: DONE, in one USB connection.
- After the apply, the sensor reads **3968 rows from row 94**, matching the kit's records (AGREE).
- Recorded clips: **3840 × 2560, 3:2**, H.264 4:2:2 10-bit, 25p, about 130 Mbps. The picture runs to the bottom edge with no black band and no colour shift.

NTSC cameras, other Macs and other macOS versions haven't been tested with this app. Please report what happens in [Issues](../../issues).

## Building from source

```bash
./build.sh                          # fetches the kit from GitHub at the commit in KIT_COMMIT
./build.sh ~/fx30-open-gate-test    # or from a local clone of the kit
```

It writes `dist/FX30-Open-Gate-mac.zip` and its SHA-256. `src/` holds the app (AppleScript), the first-launch installer and the two Terminal launchers.

## Licence

GPL-3.0, like the kit it carries. See [LICENSE](LICENSE). The kit's source, including its third-party parts and their licences, is inside the app (`Contents/Resources/kit`) and at [ArcaneLantern/fx30-open-gate-test@603508e](https://github.com/ArcaneLantern/fx30-open-gate-test/tree/603508e20e6207e101c22c1287c35dafbb36d4a5).
