#!/bin/sh
PID=$$
(
  sleep 1.5
  /usr/bin/osascript -e "tell application \"System Events\"
    if exists (first process whose unix id is $PID) then
      tell (first process whose unix id is $PID)
        if (count of windows) is 0 then
          click menu item 1 of menu 1 of menu bar item \"File\" of menu bar 1
        end if
      end tell
    end if
  end tell" >/dev/null 2>&1 || true
) &
exec "$(dirname "$0")/../../.build/xcode/Build/Products/Debug/Example.app/Contents/MacOS/Example" "$@"
