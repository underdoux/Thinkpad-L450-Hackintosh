# Installation Guide — macOS Monterey on ThinkPad L450

This EFI has passed static validation only. Treat the first boots as testing, and keep Windows (or a recovery USB) available.

## 0. Before you start

- [ ] Back up anything important on the laptop.
- [ ] USB drive, 16 GB or larger.
- [ ] Ethernet cable and a wired network. The RTL8821CE Wi-Fi does **not** work in macOS, and the online installer needs internet.
- [ ] Python 3 on the machine you use to build the USB (Windows, Linux or macOS).
- [ ] OpenCore **1.0.4** release zip (for `macrecovery`): <https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.4>

The 120 GB SSD holds Monterey. Plan for about 35 GB of free space during installation and updates. Dual-booting with Windows on this disk is possible, but tight.

## 1. Personalise the SMBIOS

The published `EFI/OC/config.plist` contains **placeholder** SMBIOS values from OpenCore's sample config (`W00000000001`, `M0000000000000001`, an all-zero UUID, ROM `112233445566`). Replace them before installing. Never reuse values from any public repository, including the original one in this repo.

1. Generate a MacBookAir7,2 serial and MLB with [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS), or with `macserial -m MacBookAir7,2` from the OpenCore 1.0.4 `Utilities` folder. Put them in `PlatformInfo/Generic/SystemSerialNumber` and `MLB`.
   - The Linux `macserial` seeds its random generator from the clock: two runs in the same second print the same serial. Generate many (`-n 1000`) and pick one at random.
2. Put a fresh UUID in `SystemUUID` (`uuidgen`, or `[guid]::NewGuid()` in PowerShell).
3. Check the serial at <https://checkcoverage.apple.com>. You want *"Please enter a valid serial number"*. If the serial is valid or in use, pick another.
4. Set `ROM` to the **MAC address of the I218-LM** (iMessage/FaceTime need a stable ROM). In Windows, run `getmac /v` and take the "Ethernet" entry; for example `A1-B2-C3-D4-E5-F6` becomes data `A1B2C3D4E5F6`.
5. **Do not commit your personalised config.plist** to a public repository. The CI check (`.github/workflows/validate-efi.yml`) fails if the committed config contains anything other than the placeholders.

Edit with [ProperTree](https://github.com/corpnewt/ProperTree), then re-run the checks in section 7.

## 2. BIOS settings (F1 at power-on)

| Menu | Setting | Value |
|---|---|---|
| Config → USB | USB UEFI BIOS Support | Enabled |
| Config → USB | USB 3.0 Mode | Enabled |
| Config → Display | Total Graphics Memory | 512 MB |
| Config → CPU | Hyper-Threading | Enabled |
| Security → Secure Boot | Secure Boot | **Disabled** (OpenCore is not signed for UEFI Secure Boot) |
| Security → Virtualization | VT-x / VT-d | Enabled is fine (`DisableIoMapper` is set) |
| Security → Security Chip | Security Chip | Disabled recommended (the TPM 1.2 is currently active; macOS ignores it) |
| Startup | UEFI/Legacy Boot | **UEFI Only**, CSM Support **No** |
| Restart | OS Optimized Defaults | Enabled |

If Windows uses BitLocker, suspend it before changing Secure Boot or TPM settings.

## 3. Create the installer USB

### From Windows or Linux (online recovery)

```
cd OpenCore-1.0.4-RELEASE/Utilities/macrecovery
python3 macrecovery.py -b Mac-E43C1C25D4880AD6 -m 00000000000000000 download
```

This downloads `com.apple.recovery.boot/` (BaseSystem.dmg + chunklist).

1. Format the USB as **FAT32** with a **GPT** partition scheme (Rufus on Windows: "Non bootable", GPT, FAT32).
2. Copy the `com.apple.recovery.boot` folder to the root of the USB.
3. Copy the `EFI` folder from **this directory** (`EFI-L450-Custom/EFI`) to the root of the USB.

```
USB/
├── com.apple.recovery.boot/
└── EFI/
    ├── BOOT/BOOTx64.efi
    └── OC/ (ACPI, Drivers, Kexts, Tools, OpenCore.efi, config.plist)
```

Recovery installs the latest Monterey release, 12.7.6.

### From a Mac (full installer)

```
softwareupdate --fetch-full-installer --full-installer-version 12.7.6
sudo /Applications/Install\ macOS\ Monterey.app/Contents/Resources/createinstallmedia --volume /Volumes/USB
sudo diskutil mount diskNs1     # the USB's EFI partition
```

Copy `EFI-L450-Custom/EFI` to the mounted EFI partition.

## 4. First boot

1. Plug in Ethernet. Press **F12** at power-on and choose the USB (UEFI).
2. The OpenCore text picker appears. Press **Space** to show extra entries: Reset NVRAM, UEFI Shell.
3. **First time only:** choose *Reset NVRAM* once, then boot the USB again.
4. Choose the macOS recovery / installer entry. A verbose log (`-v`) scrolls; this is expected.
5. In **Disk Utility**: *View → Show All Devices*, select the KLEVV SSD, then **Erase**: name `Macintosh HD`, format **APFS**, scheme **GUID Partition Map**.
   This erases the whole disk. To dual-boot, shrink the Windows partition from Windows first, and only erase the free space.
6. Quit Disk Utility, choose **Reinstall macOS Monterey**, and follow the prompts. The laptop reboots several times; each time, pick the `macOS Installer` entry in OpenCore, then `Macintosh HD`.

## 5. Post-installation

1. Copy the EFI to the internal SSD so the USB is no longer needed:
   ```
   sudo diskutil list                 # find the SSD's EFI partition, e.g. disk0s1
   sudo diskutil mount disk0s1
   cp -R /Volumes/<USB-EFI>/EFI /Volumes/EFI/
   ```
   If the partition already has `EFI/Microsoft`, copy only `EFI/OC` and `EFI/BOOT` and keep `Microsoft`. Add an OpenCore boot entry in the BIOS boot menu if needed.
2. Power settings:
   ```
   sudo pmset -a hibernatemode 0
   sudo pmset -a standby 0
   sudo pmset -a autopoweroff 0
   sudo pmset -a powernap 0
   sudo rm -f /var/vm/sleepimage
   ```
3. Verify and record results in `HARDWARE-COMPATIBILITY.md`:
   - Graphics acceleration: *About This Mac* shows "Intel HD Graphics 5500 1536 MB"; Dock transparency works.
   - Audio: speakers, headphone jack, internal mic.
   - Battery percentage and charging.
   - Keyboard, touchpad gestures, TrackPoint, brightness and volume keys.
   - Ethernet, USB 2.0/3.0 ports, sleep and wake (lid and menu).
4. Once stable, remove `-v debug=0x100` from `NVRAM → … → boot-args` (keep `keepsyms=1` if you like). Optionally set `Misc/Debug/Target` to `0`.

## 6. Step B — send the DSDT

Several fixes are present but **disabled** until they are checked against this laptop's ACPI tables: HPET/IRQ (audio), `_OSI`, battery fallback, and brightness keys.

1. In Windows, download [SSDTTime](https://github.com/corpnewt/SSDTTime) and run `SSDTTime.bat`.
2. Choose **"Dump the current system's ACPI tables"**.
3. Share the resulting `Results/ACPI` folder (DSDT.aml plus SSDTs).

With the dump you can run the first check yourself:

```
python3 -I EFI-L450-Custom/tools/check_acpi_patches.py EFI-L450-Custom/EFI/OC/config.plist Results/ACPI/*.aml
```

It reports, for every rename, how often its bytes occur in your tables. **NO MATCH** means that rename and its paired SSDT must stay disabled. A match is necessary but not sufficient: the SSDT contents must still be reviewed against the decompiled DSDT.

Do not enable the Step B entries by guesswork. They must be enabled in matched pairs (see `EFI-CHANGELOG.md`), and a rename that does not match the DSDT can stop a table from loading.

## 7. Validating after any edit

From the repository root:

```
python3 -I EFI-L450-Custom/tools/validate_efi.py EFI-L450-Custom/EFI
OpenCore-1.0.4-RELEASE/Utilities/ocvalidate/ocvalidate EFI-L450-Custom/EFI/OC/config.plist
```

Both must report no errors. Use the `ocvalidate` that matches your OpenCore version (`.exe` on Windows, `.linux` on Linux).
