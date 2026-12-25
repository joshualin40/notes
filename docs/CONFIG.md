# Config

Sync your notes with GitHub (sends your changes up, brings any others down): press **Cmd-Shift-S**, or open the command palette (**Cmd-/**) and run **Sync with GitHub**.

```space-lua
command.define {
  name = "Sync with GitHub",
  key = "Cmd-Shift-s",
  run = function()
    editor.flashNotification("Syncing with GitHub…")
    local script = [[
      cd "$(git rev-parse --show-toplevel)" || exit 1
      git add -A
      git diff --cached --quiet || git commit -q -m "Update notes $(date '+%Y-%m-%d %H:%M')" || exit 1
      git pull -q --rebase 2>&1 || { git rebase --abort 2>/dev/null; echo "same lines changed in two places - ask Claude to fix"; exit 1; }
      git push -q 2>&1
    ]]
    local r = shell.run("/bin/bash", {"-c", script})
    if r.code == 0 then
      editor.flashNotification("Synced with GitHub ✓")
    else
      editor.flashNotification("Sync failed: " .. r.stdout .. r.stderr, "error")
    end
  end
}
```
