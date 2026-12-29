<div align="center">

English | [فارسی](README.FA.md)

# Windows-No-Internet-Fix

**Fix the lying “No internet” globe — control NCSI probing and restart its service.**

Windows decides “connected, no internet” by actively probing a Microsoft endpoint (NCSI). When that probe is blocked, the globe icon lies while everything actually works. This kit gives you the switch: two `.reg` files to disable or enable active probing, and a self-elevating batch file that restarts the Network Location Awareness service (`NlaSvc`) so the change applies immediately.

[![offline 100%](https://img.shields.io/badge/offline-100%25-0b7d72)](#safety)
[![zero dependencies](https://img.shields.io/badge/dependencies-0-2ea44f)](#requirements)
[![no telemetry](https://img.shields.io/badge/telemetry-none-0b7d72)](#safety)
[![Persian and English](https://img.shields.io/badge/i18n-fa%20%C2%B7%20en-d4a72c)](#features)
[![Apache 2.0 license](https://img.shields.io/badge/license-Apache--2.0-blue)](#license)

</div>

---

## Features

- **Disable Internet Probing.reg** — sets `EnableActiveProbing = 0` under `HKLM\SYSTEM\CurrentControlSet\Services\NlaSvc\Parameters\Internet`
- **Enable Internet Probing.reg** — sets it back to `1`, the Windows default
- **Restart Network Service.bat** — self-elevates via UAC, records which dependent services are running, stops `NlaSvc` with dependents (`/y`), starts it again and restarts those recorded dependents; every step is checked and failures are reported instead of hidden (cancelling UAC changes nothing)
- No reboot needed; the tray icon refreshes within seconds

## Requirements

Windows 10/11. The `.reg` files write to HKLM, so Registry Editor will ask for administrator confirmation; the `.bat` requests UAC itself.

## Usage

1. Open the `Windows-No-Internet-Fix` folder.
2. Double-click **`Disable Internet Probing.reg`** and confirm the Registry Editor prompts. (Use **Enable** to go back to the Windows default.)
3. Double-click **`Restart Network Service.bat`** and approve UAC — `NlaSvc` restarts and the network icon re-evaluates.
4. Check the tray icon; if your connection was actually fine, the globe should clear.

## What it changes

<table width="100%">
<thead><tr><th align="left">Change</th><th align="left">Where</th><th align="left">Undo</th></tr></thead>
<tbody>
<tr><td align="left">`EnableActiveProbing` set to 0 or 1</td><td align="left">HKLM `...\NlaSvc\Parameters\Internet`</td><td align="left">Run the opposite `.reg` file</td></tr>
<tr><td align="left">`NlaSvc` stopped (with dependent services) and started; previously running dependents restarted</td><td align="left">Windows services</td><td align="left">Nothing to undo — `NlaSvc` and the dependents that were running return to running; any that fail to restart are named in the script output</td></tr>
</tbody></table>


## Safety

- ⚠️ Disabling probing does not fix a real outage — it stops Windows from *testing*, so the icon may claim “connected” even when you are not. Some apps (Office, Store, VPN clients) use NCSI status and may behave oddly either way.
- ⚠️ Restarting `NlaSvc` with `/y` also stops dependent services momentarily; expect a brief network hiccup, and do it when no critical transfer is running. The script records the running dependents first and restarts them afterwards; if one cannot be restarted it is reported by name so you can start it from `services.msc`.
- These are plain-text `.reg` files — open them in Notepad first if you want to see exactly the one value each writes.

## FAQ

**Which file do I actually need?**
If the globe lies while browsing works: Disable + Restart. To return to stock Windows behaviour: Enable + Restart.

**Is a reboot required?**
No — restarting `NlaSvc` is the point of the batch file.

**Will Windows Update undo this?**
Feature updates may reset the value to the default `1`; re-apply the Disable file if the globe returns.

## License

Released under the [Apache License 2.0](LICENSE). See [SECURITY.md](SECURITY.md) for the security policy and disclaimer.
