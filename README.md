# The Division 2 + Corsair iCUE game lighting: community workaround

This is an **unofficial, experimental workaround**, not a patch from Ubisoft or Corsair.
It has worked repeatedly on one Windows PC; results on other installations are unknown.

## Symptom
- iCUE runs and your normal static colour/profile works.
- When you start The Division 2, its game-reactive RGB lighting does not take over.
- Closing and restarting the game may eventually make the lighting work.

## Why this might help
In one set of iCUE logs, failed SDK connections coincided with about 7-15 seconds
between first and last profile-import warnings, whereas successful connections
had warning spans closer to 2-4 seconds. This timing correlation is **not** proof
of a specific root cause, timeout, or file-cache issue.

Reading Corsair's game SDK effects into Windows' file cache twice before game
launch correlated with successful first attempts on the tested PC.

## Setup
1. Download and inspect the three script files in this archive; no admin rights are required.
2. Extract all files to a folder you control (e.g. Documents\Division2-iCUE).
3. Open iCUE. Confirm Game SDK is enabled and Division 2 integration is enabled.
4. Close Division 2 if it is already running.
5. Double-click **Launch-Division2-iCUE.cmd** to prewarm the Corsair SDK effect files
   and then open the game through Ubisoft Connect.
6. Make a normal desktop shortcut to the .cmd file if desired. Keep all files together.

If the game-launch URI is not appropriate for your installation, copy your OWN
working Division 2 desktop shortcut into the extracted folder and rename that
copy `Division2-original.lnk`. The launcher uses that shortcut instead.

## What the scripts do
- Check that iCUE is running and Division 2 is not already running.
- Read only `.cueprofile` and `.cfg` files from:
  `%ProgramData%\Corsair\CUE5\GameSdkEffects\Common` and `TheDivision2`.
- Read each file twice to encourage Windows to cache it.
- Launch via Ubisoft Connect's `uplay://launch/4932/0` URI, or your own shortcut.

They do NOT modify game files, Corsair profiles, registry entries, Windows services,
anti-cheat files, antivirus settings, permissions, or PowerShell execution policy
persistently. The .cmd uses process-scoped `-ExecutionPolicy Bypass` only.

## Important
- Read any downloaded scripts before executing them. Use at your own discretion.
- This is **not** a confirmed permanent fix or a verified vendor diagnosis.
- It might work because of file caching, extra elapsed time, or another factor.
- A working first launch is only a data point; reliability needs more users/tests.
- Do not publish your raw iCUE support ZIP exports without inspecting them for
  computer names, usernames, hardware identifiers, or other private information.
- This README and the three scripts contain no machine-specific user data.

Version tested: iCUE 5.54.46 in November 2026 on a Windows PC.
