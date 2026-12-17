# Config

Push your notes to GitHub: press **Cmd-Shift-S**, or open the command palette (**Cmd-/**) and run **Push to GitHub**.

```space-lua
command.define {
  name = "Push to GitHub",
  key = "Cmd-Shift-s",
  run = function()
    editor.flashNotification("Pushing to GitHub…")
    local script = [[
      cd "$(git rev-parse --show-toplevel)" || exit 1
      git add -A
      git diff --cached --quiet || git commit -q -m "Update notes $(date '+%Y-%m-%d %H:%M')" || exit 1
      git push -q 2>&1
    ]]
    local r = shell.run("/bin/bash", {"-c", script})
    if r.code == 0 then
      editor.flashNotification("Pushed to GitHub ✓")
    else
      editor.flashNotification("Push failed: " .. r.stdout .. r.stderr, "error")
    end
  end
}
```
