# Installation Guide — macOS Monterey on ThinkPad L450

The full path from a Windows laptop to a working Monterey install. Each step links to a detailed guide.

> **Status:** this EFI passed static validation only (ocvalidate 1.0.4, repository checks). It has not been booted on hardware yet. Treat the first boots as testing and keep Windows (or a recovery USB) available. Record what you find with `TESTING-CHECKLIST.md`.

## Overview

| Step | What | Guide | Time |
|---|---|---|---|
| 0 | Check hardware, gather tools, back up | below | 15 min |
| 1 | BIOS settings | [BIOS-SETTINGS.md](BIOS-SETTINGS.md) | 5 min |
| 2 | Build the USB installer | [CREATE-USB.md](CREATE-USB.md) | 20–40 min |
| 3 | Personalise SMBIOS | [SMBIOS-GUIDE.md](SMBIOS-GUIDE.md) | 10 min |
| 4 | Boot the USB and install macOS | below | 45–90 min |
| 5 | Post-install: boot from the SSD, power settings | [POST-INSTALL.md](POST-INSTALL.md) | 15 min |
| 6 | Test and report | [TESTING-CHECKLIST.md](TESTING-CHECKLIST.md) | 30 min |
| 7 | ACPI fixes for audio, battery fallback, brightness keys | [STEP-B-ACPI.md](STEP-B-ACPI.md) | later |

If something goes wrong at any step: [TROUBLESHOOTING.md](TROUBLESHOOTING.md). Common questions: [FAQ.md](FAQ.md).

## 0. Before you start

### Is this EFI for your laptop?

It was built from the hardware report of a **ThinkPad L450, machine type 20DSS1YX25**. Two L450 units are not necessarily identical. In Windows, open *Device Manager* and compare with [HARDWARE-COMPATIBILITY.md](HARDWARE-COMPATIBILITY.md):

- Intel HD Graphics 5500 (`PCI\VEN_8086&DEV_1616`)
- Realtek ALC292 audio (`HDAUDIO\FUNC_01&VEN_10EC&DEV_0292`)
- Intel I218-LM Ethernet (`PCI\VEN_8086&DEV_15A2`)
- Synaptics touchpad (`ACPI\LEN200A`)

A different Wi-Fi card is fine. A different touchpad or audio codec may need changes.

### What you need

- [ ] USB drive, 16 GB or larger
- [ ] **Ethernet cable and a wired network.** Wi-Fi does not work in macOS on this laptop, and the recovery installer downloads macOS
- [ ] Python 3 on the computer you build the USB with
- [ ] [OpenCore 1.0.4 RELEASE](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.4), for `macrecovery`, `macserial` and `ocvalidate`
- [ ] This project's release zip (repository *Releases* page). Only its `EFI` folder goes on the USB
- [ ] [ProperTree](https://github.com/corpnewt/ProperTree) to edit `config.plist`

### Disk space and backup

- [ ] Back up everything important on the laptop. Installing macOS can erase the SSD.
- The 120 GB SSD can hold Monterey; allow **about 35 GB** free for the installation and its temporary files.
- **Dual boot with Windows** on one 120 GB SSD works, but space is tight. If you want it, shrink the Windows partition **from Windows** (*Disk Management → Shrink Volume*) before installing, and leave at least 40 GB unallocated.

## 1. BIOS

Follow [BIOS-SETTINGS.md](BIOS-SETTINGS.md). The essentials are Secure Boot **off**, **UEFI only**, and CSM **off**.

## 2. USB installer

Follow [CREATE-USB.md](CREATE-USB.md). The Windows recovery method is the simplest.

## 3. SMBIOS

Follow [SMBIOS-GUIDE.md](SMBIOS-GUIDE.md), editing the `config.plist` **on the USB**. Then validate it (see the end of this guide).

## 4. Boot the USB and install

1. Plug in **Ethernet** and the charger.
2. Power on and press **F12**. Choose the USB drive (it may show as the USB model name, or *USB HDD*).
3. The **OpenCore picker** appears as a text menu.
   - Press **Space** to show the hidden entries (*Reset NVRAM*, *UEFI Shell*).
   - **First boot only:** select **Reset NVRAM**. The laptop restarts; press F12 and choose the USB again.
4. Select the macOS entry (*macOS Base System* / *Install macOS Monterey*). Text scrolls by (verbose mode); this is normal and helps diagnose problems. Take a photo if it stops.
5. After 2–5 minutes the macOS Utilities window appears. If a language selection appears first, choose yours.
6. **Prepare the disk** in *Disk Utility*:
   - *View → Show All Devices*
   - **macOS only:** select the **KLEVV SSD** (top-level device) → **Erase** → Name `Macintosh HD`, Format **APFS**, Scheme **GUID Partition Map**.
   - **Dual boot:** do **not** erase the disk. Select the free space or the partition you created for macOS, and format only that as **APFS**.
   - Quit Disk Utility.
7. Choose **Reinstall macOS Monterey** → Continue → select `Macintosh HD`.
   - The recovery method now downloads macOS (several GB) over Ethernet.
8. The laptop restarts several times. **Each time, press F12 → USB**, and in the OpenCore picker choose:
   - **macOS Installer** while it is still installing (this entry appears after the first restart), then
   - **Macintosh HD** once the installer entry disappears.
9. Complete the setup assistant: region, keyboard, user account.
   - You can skip the Apple ID for now and sign in once you have checked your SMBIOS serial.

## 5. After installation

Follow [POST-INSTALL.md](POST-INSTALL.md) to boot without the USB, set the sleep settings, and remove the verbose boot.

## 6. Test

Go through [TESTING-CHECKLIST.md](TESTING-CHECKLIST.md) and fill in the *Verified* column of [HARDWARE-COMPATIBILITY.md](HARDWARE-COMPATIBILITY.md).

## 7. ACPI fixes (Step B)

Some fixes are deliberately disabled until checked against your laptop's ACPI tables: the audio IRQ fix, the battery fallback, brightness keys and `_OSI`. See [STEP-B-ACPI.md](STEP-B-ACPI.md).

## Validating after any edit

Run this after every change to `config.plist` or the EFI folder. From the release (or repository) folder:

```
python3 -I tools/validate_efi.py <path>/EFI
<OpenCore-1.0.4>/Utilities/ocvalidate/ocvalidate <path>/EFI/OC/config.plist
```

Use `ocvalidate.exe` on Windows and `ocvalidate.linux` on Linux. Both must report **no errors**. Always use the `ocvalidate` matching the OpenCore version in the EFI (1.0.4).
