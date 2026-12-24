# Daily prune with launchd

Replace `HOME_DIR` with the dev's home folder and `FOLDERS` with the folders to search, separated by `:`. launchd does not expand `~`.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.skill-library.prune</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/bash</string>
    <string>HOME_DIR/.claude/prune/prune.sh</string>
    <string>--apply</string>
  </array>
  <key>EnvironmentVariables</key>
  <dict>
    <key>PRUNE_ROOTS</key>
    <string>FOLDERS</string>
    <key>PATH</key>
    <string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string>
  </dict>
  <key>StartCalendarInterval</key>
  <dict>
    <key>Hour</key>
    <integer>4</integer>
    <key>Minute</key>
    <integer>0</integer>
  </dict>
  <key>StandardOutPath</key>
  <string>HOME_DIR/.claude/prune/prune.log</string>
  <key>StandardErrorPath</key>
  <string>HOME_DIR/.claude/prune/prune.log</string>
</dict>
</plist>
```

If the Mac sleeps at 04:00, launchd runs the job when it wakes.

Check it with `launchctl print gui/$(id -u)/com.skill-library.prune`. Remove it with `launchctl bootout gui/$(id -u)/com.skill-library.prune` and delete the plist.
