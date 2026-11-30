#!/bin/bash
# Opened in Terminal by "FX30 Open Gate.app": macOS lets only Terminal's processes take the camera's USB connection
# over (tested on macOS 27.2), so the app hands the apply to Terminal. Same as quick_apply.command without its intro.
exec "$(dirname "$0")/quick_apply.command" --from-app "$@"
