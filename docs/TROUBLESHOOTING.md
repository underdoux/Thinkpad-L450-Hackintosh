# Troubleshooting — ThinkPad L450 / OpenCore 1.0.4 / Monterey

Always change **one thing at a time**, re-run the validation (*Validating after any edit* in `INSTALLATION-GUIDE.md`), and note what you changed.

## Recovery procedures (read first)

| Situation | What to do |
|---|---|
| macOS no longer boots after an EFI change | Boot the USB that has the last working EFI (F12). Keep one at all times. |
| OpenCore itself fails to start | F12 → choose *Windows Boot Manager* to get back into Windows. The BIOS boot menu does not depend on OpenCore. |
| Need the original repository EFI | Check out the git tag `original-efi` (`git checkout original-efi -- EFI`), or download it from GitHub's tag page. Note: that original config does **not** boot with OpenCore 1.0.4 (see `EFI-CHANGELOG.md`). |
| Strange behaviour after changing kexts or boot-args | Picker → Space → **Reset NVRAM**. |
| Need to boot without a bad kext | In the picker, press Space, select the macOS entry and press Enter while holding **Shift** for Safe Mode, or edit `config.plist` on the USB from Windows with ProperTree (set the kext's `Enabled` to false). |
| Mount the EFI partition from Windows | Admin terminal: `mountvol X: /s`, then edit `X:\EFI\OC\config.plist`. |

## Boot stage

| Symptom | Likely cause | Fix |
|---|---|---|
| No OpenCore picker; laptop boots Windows | USB not picked as UEFI, or Secure Boot on | F12 → the USB's UEFI entry; disable Secure Boot |
| `OCB: LoadImage failed - Security Violation` | Secure Boot or `SecureBootModel` with a mismatched installer | Disable BIOS Secure Boot. As a temporary test only, set `Misc/Security/SecureBootModel` to `Disabled` (this turns Apple Secure Boot off; revert afterwards) |
| Stuck at `EB|#LOG:EXITBS:START` | Booter quirks / memory map | Confirm `OpenRuntime.efi` is enabled; reset NVRAM; confirm CSM is off |
| Picker shows no macOS entry | `ScanPolicy` / HFS driver | `OpenHfsPlus.efi` must be enabled; `ScanPolicy` is 0 (scans everything) |
| Kernel panic early with `Lilu` or `VirtualSMC` | Load order changed | Keep the order from `EFI-CHANGELOG.md`; run `validate_efi.py` |
| Stuck after `IOConsoleUsers: gIOScreenLock…` / black screen | Framebuffer | Check the iGPU path is exactly `PciRoot(0x0)/Pci(0x2,0x0)`. Test once with `-igfxvesa` in boot-args (no acceleration) to confirm the cause. Do **not** try random `ig-platform-id` values |
| Prohibited sign (🚫) during install | USB port / recovery image | Use a different USB port; re-download recovery; reset NVRAM |

## Graphics and display

| Symptom | Fix |
|---|---|
| 7 MB VRAM, no transparency | WhateverGreen not loading or properties not applied. Check the device path; check `framebuffer-patch-enable` is present |
| Glitches or freeze in the GUI | DVMT too small for the framebuffer. `framebuffer-stolenmem 00003001` and `framebuffer-fbmem 00009000` must both be present |
| No brightness slider | `SSDT-PNLF` failed to load. Check in IORegistryExplorer that `PNLF` exists under `VID`; if the DSDT uses a different name, send the DSDT (Step B) |
| Mini DisplayPort output not detected | Not tested yet. Hot-plug after login; report the result before trying connector patches |

## Audio (ALC292)

1. Confirm AppleALC loads: `kextstat | grep -i applealc` (Monterey prints a deprecation notice for `kextstat`; the output is still valid).
2. Try layouts **15 → 28 → 32 → 12**. Change `DeviceProperties → PciRoot(0x0)/Pci(0x1b,0x0) → layout-id` (`0F000000`, `1C000000`, `20000000`, `0C000000`). For quick tests, `alcid=28` in boot-args overrides it.
3. If no layout produces output, the likely cause is the HPET/IRQ conflict. That fix is Step B (needs the DSDT); do not enable `SSDT-DEVICES` without its patches.
4. Headphone/mic switching problems can be layout-specific; record which layout worked best for which output.

`alcid=17` will never work: ALC292 has no layout 17.

## Keyboard, touchpad and TrackPoint

| Symptom | Fix |
|---|---|
| No keyboard or touchpad in the installer | Check that VoodooPS2Controller **and** its plug-ins VoodooInput, VoodooPS2Keyboard and VoodooPS2Trackpad are enabled, in that order |
| Touchpad works but no gestures | VoodooInput must be the copy inside `VoodooPS2Controller.kext/Contents/PlugIns`; never add a second standalone VoodooInput |
| Touchpad settings odd (sensitivity, clicking) | Tunables are in `SSDT-KBD-L450.dsl` (RMCF); recompile with `iasl` after editing |
| Brightness keys do nothing | BrightnessKeys relies on the DSDT notifying the display. If it doesn't, the alternative (original `SSDT-KBD` + `_Q14`/`_Q15` renames) is Step B |
| Keys stop working after sleep | Known issue in the original build. Report it with the DSDT; check `log show --last 5m | grep -i ps2` after wake |

## Battery and power

| Symptom | Fix |
|---|---|
| No battery percentage | Confirm ECEnabler and SMCBatteryManager both load. If ECEnabler alone is not enough, the fallback is `SSDT-BATT` **together with** its 4 renames, after DSDT verification. Never enable SSDT-BATT without its renames |
| Battery status slow to update after wake | Note how long it takes; part of Step B investigation |
| Instant wake after sleep | `pmset -g log | grep -i wake` shows the wake reason. USB `_PRW` fixes need the DSDT |
| Laptop does not wake from lid | The lid fix lives in `SSDT-BATT` (`_WAK`/`_L0D`). Collect the logs and do Step B |
| Wakes but screen stays black | Press a key or close and reopen the lid; collect `pmset -g log` |

## Ethernet, Wi-Fi, USB

| Symptom | Fix |
|---|---|
| No Ethernet | IntelMausi must load; the BIOS Network → "Ethernet LAN Option ROM" setting does not affect macOS |
| No Wi-Fi / Bluetooth | Expected: RTL8821CE has no stable Monterey driver. See `HARDWARE-COMPATIBILITY.md` for alternatives |
| A USB port does not work | Monterey sees all 15 xHCI ports without a map. If one is dead, note which port; a USB map will be generated on this unit later |

## Collecting information for a bug report

```
sudo dmesg | grep -iE "lilu|weg|alc|voodoo|mausi|ecenabler|batt" > ~/Desktop/kext-log.txt
log show --last boot --predicate 'process == "kernel"' > ~/Desktop/kernel-log.txt
kextstat | grep -v com.apple > ~/Desktop/kexts.txt
pmset -g log | tail -200 > ~/Desktop/pmset.txt
```

Use IORegistryExplorer to save the IORegistry. Include which `config.plist` change was made last.
