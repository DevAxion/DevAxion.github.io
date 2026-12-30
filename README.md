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
2  [ ]  Reset Start pins
3  [x]  Web results in Start search
4  [x]  Widgets and news
5  [x]  Telemetry
6  [x]  Activity history and Recall
7  [x]  Copilot
8  [x]  Bloatware apps
9  [ ]  Temporary files

1-9 select / unselect    A all    N none
P  preview    C  CLEAN    R  restore previous state    Q  quit
```

Press a number to select or unselect, **P** to see exactly what will change, **C** to clean. Explorer restarts by itself; restart the computer to finish.

Ran an older version? Run it again and press **C**: only the missing items are added.

## What it turns off

| # | Item | Details |
|---|---|---|
| 1 | Ads and suggestions | Start menu suggestions and recent files, the phone panel in Start, the "Learn about this picture" desktop icon, lock screen ads, tips and "get the most out of Windows" screens, auto-installed games, OneDrive and Office ads in Explorer, advertising ID, suggestion notifications. Also hides the Recent / Recommended section in Start (recent files and apps). |
| 2 | Reset Start pins (off by default) | Windows 11, any edition (Home, Pro, Enterprise). Removes **all** pinned Start icons, including install-on-click ads like WhatsApp, LinkedIn, Adobe Express, for every user and for new accounts. Your own pins go too, so use it on new PCs. The old layout is backed up and **R** puts it back. Uses the empty Start layout from [Win11Debloat](https://github.com/Raphire/Win11Debloat) (MIT) |
| 3 | Web results in Start search | Bing results and search highlights |
| 4 | Widgets and news | Weather and news on the taskbar, Widgets board. On newer Windows 11 these settings are locked, so the Windows Web Experience Pack app is removed (reinstall from Microsoft Store) |
| 5 | Telemetry | Diagnostic data set to the minimum, DiagTrack, dmwappushservice, RetailDemo and MapsBroker services, customer experience and compatibility tasks, feedback prompts |
| 6 | Activity history and Recall | Activity history, Recall screenshots |
| 7 | Copilot | Turns Copilot off and removes the app. Reinstall it from Microsoft Store when needed |
| 8 | Bloatware apps | Microsoft extras: Bing News, Bing Weather, Bing Search, Get Help, Tips, Solitaire, People, Feedback Hub, Maps, Mixed Reality Portal, 3D Viewer, Skype, Microsoft 365 hub, Cortana, Clipchamp, Family, Movies & TV, old Mail and Calendar, Dev Home. **Third-party apps you installed (WhatsApp, Spotify, Netflix...) are never removed**; only copies pre-loaded by Windows or the PC maker for new accounts are unloaded |
| 9 | Temporary files (off by default) | Deletes temp files older than one day |

**Not touched:** Windows Update, Defender, Microsoft Store, search itself, printers, network, Outlook, To Do. Pinned Start icons that are only download shortcuts (for example WhatsApp, LinkedIn, Adobe Express on a new PC) stay unless you select **2**. Windows does not let scripts unpin single icons, so item 2 clears them all.

Lines marked `skip (protected by Windows)` are settings that Windows does not let scripts change. They are not errors.

## Undo

Run CleanWin again and press **R**. Every changed setting goes back to its previous value. Undo data is saved after each change, so **R** also works if cleaning was interrupted. CleanWin also tries to create a Windows restore point before cleaning (Windows allows one per 24 hours).

Removed apps do not come back automatically: reinstall them from Microsoft Store. Deleted temp files cannot be restored.

## Notes

- Settings may show "Some settings are managed by your organization". This is expected: CleanWin uses policy settings.
- Ads and search settings apply to the user who runs CleanWin. Telemetry, services and apps apply to the whole computer.
- Big Windows updates can turn some settings back on. Press **R**, then clean again.
- On domain computers, use Group Policy instead.
- Try it on a test computer first. You use it at your own risk.

## License

[MIT](LICENSE)

---

## Apps and AdminApps: install programs from a menu

Two more small menu programs. They install the apps you pick with **winget** (built into Windows 10 and 11). Nothing is selected at start: you choose what you want. Apps that are already installed are marked and skipped.

**Everyday programs** (browsers, VLC, 7-Zip, PDF reader, LibreOffice, Telegram, Zoom, Teams, AnyDesk...):

```powershell
irm devaxion.github.io/apps.ps1 | iex
```

**Sysadmin and developer tools** (PowerShell 7, Terminal, PuTTY, WinSCP, Wireshark, Nmap, IP scanners, VPN clients, Sysinternals, PowerToys, Git, VS Code, Node.js, Python, .NET, Docker, Postman, HeidiSQL...):

```powershell
irm devaxion.github.io/adminapps.ps1 | iex
```

Keys: type numbers to select (several at once: `1 4 7`), **A** all, **N** none, **I** install, **Q** quit.
