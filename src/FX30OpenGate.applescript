-- FX30 Open Gate: a one-button Mac app for the ArcaneLantern/fx30-open-gate-test kit's 4K open gate (Sony FX30,
-- firmware 6.01). The app carries the kit; on first launch install_kit.sh copies it to
-- ~/Library/Application Support/FX30 Open Gate/ and sets up its Python tools.
-- macOS (tested on 27.2) lets only Terminal's processes take the camera's USB connection over, so the apply itself
-- runs in a Terminal window (app_apply.command); this app shows the checklist, checks the camera and opens it.
-- Build: ./build.sh

property appTitle : "FX30 Open Gate"

on run
	set macDir to prepareKit()
	if macDir is "" then return

	display dialog "Before you apply open gate:" & return & return & ¬
		"1. Camera on firmware 6.01 (MENU > Setup > Setup Option > Version), USB Connection Mode: Mass Storage." & return & ¬
		"2. File Format XAVC S 4K at 24p (25p on a PAL camera). S&Q, Proxy Recording and De-Squeeze Display off." & return & ¬
		"3. Press MODE and choose a stills mode (P, A, S or M)." & return & ¬
		"4. Take the battery out for 10 seconds, put it back and switch on. Don't go to Movie." & return & ¬
		"5. Connect the camera to this Mac with a USB data cable." & return & return & ¬
		"The camera is checked first and nothing changes unless the check passes. The change is in the camera's memory only: taking the battery out returns it to stock." ¬
		buttons {"Cancel", "Apply Open Gate"} default button "Apply Open Gate" with title appTitle with icon note

	repeat until cameraConnected()
		display dialog "The FX30 isn't connected yet." & return & return & ¬
			"Switch it on, check USB Connection Mode is Mass Storage, plug in the USB cable, then click Try Again." ¬
			buttons {"Cancel", "Try Again"} default button "Try Again" with title appTitle with icon caution
	end repeat

	display dialog "A Terminal window opens and applies open gate (about a minute)." & return & return & ¬
		"• Type your Mac password there when it asks (nothing shows as you type) and press Return. It's needed to take the camera over from macOS's own USB driver." & return & ¬
		"• Leave the USB cable in and the camera on until it says OPEN GATE IS ON or NOT APPLIED." & return & ¬
		"• Then follow what it says and close the window." ¬
		buttons {"Cancel", "Open Terminal"} default button "Open Terminal" with title appTitle with icon note
	do shell script "open -a Terminal " & quoted form of (macDir & "/app_apply.command")
end run

-- Installs the carried kit on first launch (and after an app update with a new kit); returns its macos folder.
on prepareKit()
	set kitSrc to POSIX path of (path to resource "kit")
	set commit to do shell script "cat " & quoted form of (POSIX path of (path to resource "KIT_COMMIT"))
	set installer to POSIX path of (path to resource "install_kit.sh")
	set supportDir to (POSIX path of (path to home folder)) & "Library/Application Support/FX30 Open Gate/kit-" & (text 1 thru 12 of commit) & "/macos"
	set firstRun to not fileExists(supportDir & "/.venv/bin/python")
	if firstRun then
		display dialog "First launch: FX30 Open Gate sets up its tools in your Library folder. This takes about a minute and needs the internet, once." ¬
			buttons {"Cancel", "Set Up"} default button "Set Up" with title appTitle with icon note
		set progress total steps to -1
		set progress description to "Setting up…"
		set progress additional description to "Installing the kit's Python tools. This happens only once."
	end if
	try
		set out to do shell script "/bin/bash " & quoted form of installer & " " & quoted form of kitSrc & " " & quoted form of commit
		return paragraph -1 of out
	on error errMsg number errNum
		if errMsg contains "NEED_PYTHON" then
			display dialog "FX30 Open Gate needs Python 3 (3.9 or later), which isn't installed." & return & return & ¬
				"Install it in one of these ways, then open the app again:" & return & ¬
				"• If macOS offers to install the Command Line Tools, click Install." & return & ¬
				"• Or download Python from python.org." ¬
				buttons {"Open python.org", "OK"} default button "OK" with title appTitle with icon caution
			if button returned of result is "Open python.org" then open location "https://www.python.org/downloads/macos/"
		else
			display dialog "Setup failed. Check your internet connection and open the app again." & return & return & lastLines(errMsg) ¬
				buttons {"OK"} default button "OK" with title appTitle with icon stop
		end if
		return ""
	end try
end prepareKit

on fileExists(p)
	try
		do shell script "test -e " & quoted form of p
		return true
	on error
		return false
	end try
end fileExists

-- The same I/O Registry query the kit uses; the camera in Mass Storage names itself ILME-FX30.
on cameraConnected()
	try
		do shell script "ioreg -r -c IOUSBHostDevice -l -w0 | grep -q ILME-FX30"
		return true
	on error
		return false
	end try
end cameraConnected

on lastLines(t)
	try
		return do shell script "printf '%s' " & quoted form of t & " | tail -6"
	on error
		return t
	end try
end lastLines
