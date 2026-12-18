# CleanWin

Turn off ads, telemetry and bloatware on Windows 10 and Windows 11 from a simple menu.

## Run

Open **PowerShell** and type:

```powershell
irm devaxion.github.io/cleanwin.ps1 | iex
```

If PowerShell is not running as administrator, CleanWin asks for permission and opens an administrator window by itself.

## Menu

```
1  [x]  Ads and suggestions
2  [x]  Web results in Start search
3  [x]  Widgets and news
4  [x]  Telemetry
5  [x]  Activity history and Recall
6  [x]  Copilot
7  [x]  Bloatware apps
8  [ ]  Temporary files

1-8 select / unselect    A all    N none
P  preview    C  CLEAN    R  restore previous state    Q  quit
```

Press a number to select or unselect, **P** to see exactly what will change, **C** to clean. Explorer restarts by itself; restart the computer to finish.

Ran an older version? Run it again and press **C**: only the missing items are added.

Use WhatsApp on this PC? Unselect **7** first, or reinstall WhatsApp from Microsoft Store afterwards.

## What it turns off

| # | Item | Details |
|---|---|---|
| 1 | Ads and suggestions | Start menu suggestions and recent files, the phone panel in Start, the "Learn about this picture" desktop icon, lock screen ads, tips and "get the most out of Windows" screens, auto-installed games, OneDrive and Office ads in Explorer, advertising ID, suggestion notifications |
| 2 | Web results in Start search | Bing results and search highlights |
| 3 | Widgets and news | Weather and news on the taskbar, Widgets board. On newer Windows 11 these settings are locked, so the Windows Web Experience Pack app is removed (reinstall from Microsoft Store) |
| 4 | Telemetry | Diagnostic data set to the minimum, DiagTrack, dmwappushservice, RetailDemo and MapsBroker services, customer experience and compatibility tasks, feedback prompts |
| 5 | Activity history and Recall | Activity history, Recall screenshots |
| 6 | Copilot | Turns Copilot off and removes the app. Reinstall it from Microsoft Store when needed |
| 7 | Bloatware apps | **WhatsApp**, LinkedIn, Adobe Express, Picsart, Netflix, Bing News, Bing Weather, Bing Search, Get Help, Tips, Solitaire, People, Feedback Hub, Maps, Mixed Reality Portal, 3D Viewer, Skype, Microsoft 365 hub, Cortana, Clipchamp, Family, Movies & TV, old Mail and Calendar, Dev Home, Candy Crush, Spotify, Disney+, TikTok, Facebook, Instagram, Prime Video |
| 8 | Temporary files (off by default) | Deletes temp files older than one day |

**Not touched:** Windows Update, Defender, Microsoft Store, search itself, printers, network, Outlook, To Do. Pinned Start icons that are only download shortcuts (for example WhatsApp, LinkedIn, Adobe Express on a new PC) stay: right-click and choose **Unpin from Start**.

Lines marked `skip (protected by Windows)` are settings that Windows does not let scripts change. They are not errors.

## Undo

Run CleanWin again and press **R**. Every changed setting goes back to its previous value. A Windows restore point is also created before cleaning.

Removed apps do not come back automatically: reinstall them from Microsoft Store. Deleted temp files cannot be restored.

## Notes

- Settings may show "Some settings are managed by your organization". This is expected: CleanWin uses policy settings.
- Ads and search settings apply to the user who runs CleanWin. Telemetry, services and apps apply to the whole computer.
- Big Windows updates can turn some settings back on. Press **R**, then clean again.
- On domain computers, use Group Policy instead.
- Try it on a test computer first. You use it at your own risk.

## License

[MIT](LICENSE)
