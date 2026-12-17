# Installing Resonant on Windows: troubleshooting

Plain English, no programming needed. For anyone installing the Resonant MSI on a Windows PC.

Honest status: the installer has been installed, started, upgraded and removed automatically on a Windows test
machine, but it has **not** been tried on many real home PCs with speakers or a DAC yet. If something goes wrong,
this page and the diagnostics script (section 6) are how to get it fixed.

## 1. Before you install (2 minutes)

1. **Windows version.** Press Win+R, type `winver`, Enter. You need **Windows 10 (version 1809 or newer) or
   Windows 11, 64-bit**. Windows 7, 8 and 32-bit Windows do not work. Windows on ARM (Surface Pro X and similar)
   has not been tried.
2. **Disk space.** About **1.5 GB free** on drive C: (the MSI is about 380 MB, the installed app about 550 MB).
3. **The file is complete and untouched.** The file is large, so a broken download is the most common first
   problem. Open PowerShell (Start, type `powershell`) and run (change the file name to yours):

   ```
   Get-FileHash "$HOME\Downloads\Resonant-0.4.4.msi" -Algorithm SHA256
   ```

   Compare the long `Hash` value with the SHA-256 shown next to the download (a `.sha256` file or the release page).
   Upper or lower case does not matter. **Every character must match.** If it does not, delete the file and
   download it again (a different network or browser helps).
4. **Close Resonant** if an older one is running, including the tray icon near the clock (right-click, Quit).
5. You do **not** need to be an administrator. Resonant installs for your Windows account only.

## 2. Normal install

1. Double-click the `.msi` file.
2. If a blue **"Windows protected your PC"** box appears, see section 3.
3. One page shows the licence (GPL-3.0). Tick **I accept** and click **Install**. There is no folder question and
   no password prompt. It takes about a minute.
4. Click **Finish**. Start **Resonant** from the Start menu (folder "Resonant") or the desktop icon.
5. The first start can take **20 to 30 seconds** before the window appears. That is normal. Wait before
   clicking again.

Where it goes: `%LOCALAPPDATA%\ResonantApp` (type that in the File Explorer address bar).

## 3. The blue "Windows protected your PC" box (SmartScreen)

Resonant is a small personal project and its installer is **not digitally signed** (a signing certificate costs
money every year). Windows therefore says the publisher is unknown. That is expected and says nothing about
whether the file is safe by itself; the SHA-256 check in section 1 is how you know it is the file that was
published.

- Click **More info**, then **Run anyway**.
- If there is **no "Run anyway" button** at all, your PC has **Smart App Control** switched on (Windows Security >
  App & browser control > Smart App Control). It blocks every unsigned app and offers no way around it. Your
  choices: turn Smart App Control off (it is your PC and your call; on many Windows versions it cannot be turned
  back on afterwards without resetting Windows), or wait for a signed release.
- A downloaded file can also show **Properties > Unblock** (right-click the file > Properties, tick Unblock
  at the bottom, OK) which removes the "from the internet" mark.

## 4. Symptom, cause, fix

| What you see | Likely cause | What to do |
|---|---|---|
| Double-click does nothing, no window | SmartScreen box hidden behind another window; the download is incomplete; "Windows Installer" service is stopped | Wait 30 s. Check the taskbar. Re-check the SHA-256. Win+R, `services.msc`, find "Windows Installer", Start it. Try section 5 (command line) |
| "Windows protected your PC", no Run anyway | Smart App Control is on | Section 3 |
| **Error 1618** "Another installation is already in progress" | Windows is busy installing something else (often Windows Update) | Wait 5 minutes, close other installers, restart the PC, try again |
| **Error 1603** "Fatal error during installation" | A generic failure: antivirus blocked it, disk full, a leftover of an old install, a folder that cannot be written | Make the log (section 5) and look for the first line with `Return value 3`. Pause antivirus for the install (section 7), free disk space, uninstall any older Resonant first (section 8) |
| **Error 1625** "blocked by system policy" | A work or school PC, or a Windows policy, forbids installing MSIs | Needs the PC's administrator. Use the portable zip if one was given to you (section 9) |
| **Error 1638** "Another version of this product is already installed" | The same version is already there (or half there) | Settings > Apps > Installed apps > Resonant > Uninstall, then install again. If it is not in the list, section 8 |
| **Error 1601 / 1719 / 1720** | Windows Installer service itself is broken or disabled | Restart the PC. Win+R `services.msc`, set "Windows Installer" to Manual and Start it |
| **Error 2203 / 2755 / 1920** | Access or antivirus problem writing a file | Close other programs, pause antivirus, retry; send the log |
| "Another version of this product is already installed" when you wanted to upgrade | Normal Windows wording for "same version": you are installing the same build again | Uninstall first (your library and settings stay), install again |
| Antivirus says "threat" / the file vanishes after download | A false alarm is possible for an unsigned installer; the antivirus may have quarantined it | Check the SHA-256 of the file you downloaded matches. Restore it from the antivirus quarantine or add an exception for the file and `%LOCALAPPDATA%\ResonantApp`. If the hash does not match, delete it |
| Installs, but the window opens and **closes at once** / nothing appears | A crash at start (graphics driver, missing file, antivirus removed a file) | Run the self-check (below). Run the diagnostics script (section 6) and send the zip |
| Window is **blank, black or white**, or flickers | Graphics driver problem | Update the graphics driver from the PC maker or the GPU maker (Intel, AMD, NVIDIA). Restart. Try again |
| Starts, but **no sound** or "libmpv not loaded" | The audio engine could not start: usually a missing `vulkan-1.dll` (comes with the graphics driver), or antivirus removed `libmpv-2.dll` | Update the graphics driver. Check `%LOCALAPPDATA%\ResonantApp\app\resources\libmpv-2.dll` exists (if not, reinstall after allowing it in antivirus). Check the output device in Windows sound settings. Run the self-check |
| Sound plays in other apps but Resonant is silent in bit-perfect mode | Another app holds the DAC in exclusive mode, or the DAC refuses the format | Close the other app. Try DSP mode in Resonant's playback mode settings. Pick the DAC explicitly in the output list |
| **Windows Firewall** asks to allow Resonant | Normal when you use Listen Together or music on your home network: Resonant then talks to other devices on your network | "Private networks" is enough. Deny it if you do not use those features; playback of your own files still works |
| A Resonant link or "Open with" does not work | File types are set up by the installer; link types (`resonant://`) are not | Double-click `%LOCALAPPDATA%\ResonantApp\app\resources\Resonant-register.bat` once |
| User name has accents or symbols, or the PC is in a language other than English, and it will not start | Unusual characters in the folder path are the least tested case | Run the self-check and send the diagnostics zip. This is a bug to report |
| Start menu entry missing after install | The install did not complete | Section 8 (reinstall) |

**The self-check** (a quick built-in health test): quit Resonant (tray icon too), press Win+R and paste:

```
"%LOCALAPPDATA%\ResonantApp\Resonant.exe" --self-check --window
```

Wait until a small window opens and closes by itself (under a minute). Then open
`%LOCALAPPDATA%\Resonant\Logs\self-check.txt`. The last line says `Result PASS` or `Result FAIL (...)`. A FAIL names
the part that is broken. The file holds no passwords or sign-in tokens.

## 5. Getting a detailed installer log

In PowerShell, in the folder with the MSI (change the file name to yours):

```
msiexec /i "$HOME\Downloads\Resonant-0.4.4.msi" /l*v "$env:TEMP\resonant-install.log"
```

Run it again as it failed, then open `%TEMP%\resonant-install.log` (type `%TEMP%` in the File Explorer address bar).
Search for `Return value 3`: the lines just above it name the real problem. The log is large (a few MB). Do not
post it publicly without reading it; it holds folder names.

## 6. One-click diagnostics for sending to the developer

[`collect-diagnostics.ps1`](collect-diagnostics.ps1) (save it into your Downloads folder; it is plain text you can read first) makes
**one zip on your Desktop**. It is read-only: it collects the Windows version, whether Resonant is installed, the
last lines of the installer log and of Resonant's own log, matching Event Viewer errors and any antivirus
detections. It hides your Windows user name and removes password and token-like text. It does **not** read your
library, settings, sign-ins or Credential Manager. Run:

```
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\Downloads\collect-diagnostics.ps1"
```

If Windows says the script is blocked, run `Unblock-File "$HOME\Downloads\collect-diagnostics.ps1"` first. Open
the zip and read it before sending if you like. For a full installer log, make it first (section 5).

## 7. Antivirus and quarantine

Unsigned installers that contain a Java runtime and native audio libraries are sometimes flagged by antivirus by
mistake. If Windows Security shows a detection: open Windows Security > Virus & threat protection > Protection
history, and see which file. If it is the MSI or something inside `%LOCALAPPDATA%\ResonantApp`, and the SHA-256
matches (section 1), choose **Restore** and **Allow on device**, or add a folder exclusion for
`%LOCALAPPDATA%\ResonantApp`. Then reinstall. If the SHA-256 does not match, do not allow it.

## 8. Clean uninstall and reinstall

1. Quit Resonant (tray icon: right-click, Quit).
2. If you ever ran `Resonant-register.bat`, run `%LOCALAPPDATA%\ResonantApp\app\resources\Resonant-unregister.bat`.
3. Settings > Apps > Installed apps > **Resonant** > Uninstall. This removes the program, the Start menu entry and
   the desktop icon. **Your library, settings and sign-ins stay.**
4. If Resonant is not in the list but the install is stuck, or you want a completely fresh start, in PowerShell:

   ```
   Remove-Item -Recurse -Force "$env:LOCALAPPDATA\ResonantApp"
   ```

   If Windows Installer still believes it is installed, Microsoft's "Program Install and Uninstall troubleshooter"
   (search for it) removes the broken entry.
5. For a **fully clean slate** (this deletes your Resonant library data and settings) also delete
   `%LOCALAPPDATA%\Resonant`, `%USERPROFILE%\.javacpp\cache`, `%USERPROFILE%\.skiko`, `%USERPROFILE%\.openjfx`.
   Sign-ins live in Credential Manager (Control Panel > Credential Manager > Windows Credentials, entries starting
   `Resonant/`). Settings are in the registry key `HKEY_CURRENT_USER\Software\JavaSoft\Prefs\com\resonant\desktop`.
6. Install the MSI again (section 2).

**Updating** later: quit Resonant (and its tray icon), then run the newer MSI. Your data stays. Do not install an
older MSI over a newer one.

## 9. Fallback: the portable zip (if one is offered)

A portable zip (about 390 MB) exists for testers: it needs no installer, no Windows Installer service and no
installation rights. Unzip the whole folder somewhere you can write (Desktop or `D:\Apps`, **not** from inside
the zip), double-click `Resonant.bat`. `Resonant-self-check.bat` in the same folder runs the self-check. It has
fewer features (no volume-flyout media card, DSP mode through Java Sound, no Automix analyser) and has had even
less real-PC testing. There is no per-user MSI variant beyond the normal MSI: the normal MSI is already per-user.

## 10. Where things are

| What | Where |
|---|---|
| The program | `%LOCALAPPDATA%\ResonantApp` |
| Resonant's own logs | `%LOCALAPPDATA%\Resonant\Logs\desktop.log` and `self-check.txt` |
| Library data, caches | `%LOCALAPPDATA%\Resonant\Data` and `\Cache` |
| Settings | Registry: `HKEY_CURRENT_USER\Software\JavaSoft\Prefs\com\resonant\desktop` |
| Passwords and sign-in tokens | Windows Credential Manager, entries `Resonant/...` (never in a file) |
| Downloaded songs | `%USERPROFILE%\Music\Resonant` |
| Installer log you made | `%TEMP%\resonant-install.log` |
