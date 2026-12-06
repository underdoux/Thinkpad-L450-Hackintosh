# Lenovo ThinkPad L450 — OpenCore EFI for macOS Monterey

[![Validate EFI](https://github.com/underdoux/Thinkpad-L450-Hackintosh/actions/workflows/validate-efi.yml/badge.svg)](https://github.com/underdoux/Thinkpad-L450-Hackintosh/actions/workflows/validate-efi.yml)
[![Release](https://img.shields.io/github/v/release/underdoux/Thinkpad-L450-Hackintosh?include_prereleases&label=release)](https://github.com/underdoux/Thinkpad-L450-Hackintosh/releases)

An OpenCore **1.0.4** EFI for the Lenovo ThinkPad L450, built for **macOS Monterey 12.7.6** with native Intel HD 5500 acceleration. It keeps SIP and Apple Secure Boot enabled, and uses no OpenCore Legacy Patcher root patches.

> [!WARNING]
> **Pre-release — static validation only.** The EFI passes `ocvalidate` 1.0.4 and the repository's CI checks, and all binaries match the official releases, but it has **not yet been booted on hardware**. Keep Windows or a recovery USB available, and report what you find ([testing checklist](docs/TESTING-CHECKLIST.md)).

## Hardware

Built from the hardware report of this unit. Compare with yours in Windows *Device Manager* before installing.

| Component | Model | ID |
|---|---|---|
| Laptop | ThinkPad L450, machine type 20DSS1YX25 | BIOS JDET69WW 1.31 (factory) |
| CPU | Intel Core i5-5300U (Broadwell-U, 2C/4T) | — |
| Graphics | Intel HD Graphics 5500, 1366×768 panel | 8086:1616 |
| RAM | 16 GB DDR3-1600 | — |
| Storage | KLEVV NEO N500 120 GB SATA SSD | AHCI 8086:9C83 |
| Audio | Realtek ALC292 | 10EC:0292 |
| Ethernet | Intel I218-LM | 8086:15A2 |
| Wi-Fi / Bluetooth | Realtek RTL8821CE | 10EC:C821 / USB 0BDA:C024 |
| Touchpad | Synaptics + TrackPoint | ACPI\LEN200A |

SMBIOS: **MacBookAir7,2** (Broadwell-U, supported up to Monterey).

## Status

"Expected" means the driver officially supports the device; it is not yet a hardware test result. Full table: [HARDWARE-COMPATIBILITY.md](docs/HARDWARE-COMPATIBILITY.md).

| Feature | Status | Notes |
|---|---|---|
| Graphics acceleration (QE/CI, Metal) | Expected | WhateverGreen, `ig-platform-id 0x16260006` |
| Backlight slider | Expected | SSDT-PNLF |
| Brightness keys | To be tested | BrightnessKeys.kext; alternative in Step B |
| Keyboard, touchpad gestures, TrackPoint | Expected | VoodooPS2 2.3.7 |
| Audio (speakers, jack, mic) | To be tested | AppleALC, layout-id 15 (alternatives 28, 32, 12) |
| Battery status | To be tested | ECEnabler + SMCBatteryManager |
| Ethernet | Expected | IntelMausi |
| USB 2.0 / 3.0 | Expected | 15 ports, within macOS's limit; a port map comes later |
| Sleep / wake, lid | To be tested | Hibernation disabled |
| Webcam | Expected | Native UVC |
| Mini DisplayPort | To be tested | Default connector |
| VGA port | Not supported | — |
| **Wi-Fi / Bluetooth (RTL8821CE)** | **Not supported** | No stable Monterey driver; see [FAQ](docs/FAQ.md) |
| Card reader (RTS5227) | Not included | Experimental drivers only |

## Quick start

1. **Download** the latest zip from [Releases](https://github.com/underdoux/Thinkpad-L450-Hackintosh/releases) and check its SHA-256.
2. **BIOS:** Secure Boot off, UEFI only, CSM off → [BIOS-SETTINGS.md](docs/BIOS-SETTINGS.md)
3. **USB installer** from Windows, Linux or macOS → [CREATE-USB.md](docs/CREATE-USB.md)
4. **Personalise SMBIOS.** The config ships with placeholders → [SMBIOS-GUIDE.md](docs/SMBIOS-GUIDE.md)
5. **Install** with Ethernet connected → [INSTALLATION-GUIDE.md](docs/INSTALLATION-GUIDE.md)
6. **Post-install:** boot from the SSD, sleep settings → [POST-INSTALL.md](docs/POST-INSTALL.md)
7. **Test and report** → [TESTING-CHECKLIST.md](docs/TESTING-CHECKLIST.md)

Only the **`EFI`** folder goes on the USB / EFI partition.

## Documentation

| Guide | Contents |
|---|---|
| [INSTALLATION-GUIDE.md](docs/INSTALLATION-GUIDE.md) | Step-by-step walkthrough (start here) |
| [BIOS-SETTINGS.md](docs/BIOS-SETTINGS.md) | Required and recommended BIOS settings |
| [CREATE-USB.md](docs/CREATE-USB.md) | Building the installer on Windows, Linux or macOS |
| [SMBIOS-GUIDE.md](docs/SMBIOS-GUIDE.md) | Generating your own serial, MLB, UUID and ROM |
| [POST-INSTALL.md](docs/POST-INSTALL.md) | Booting from the SSD, dual boot, power settings, updates |
| [TESTING-CHECKLIST.md](docs/TESTING-CHECKLIST.md) | What to test and how |
| [TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) | Problems by symptom, and recovery |
| [STEP-B-ACPI.md](docs/STEP-B-ACPI.md) | ACPI fixes waiting for a DSDT check |
| [HARDWARE-COMPATIBILITY.md](docs/HARDWARE-COMPATIBILITY.md) | Per-device status and IDs |
| [EFI-CHANGELOG.md](docs/EFI-CHANGELOG.md) | Every change and why |
| [FAQ.md](docs/FAQ.md) | Monterey, Wi-Fi, dual boot, updates |

## Repository layout

```
EFI/            OpenCore EFI: copy this folder to the USB / EFI partition
  BOOT/BOOTx64.efi
  OC/  ACPI/ Drivers/ Kexts/ Tools/ OpenCore.efi config.plist
ACPI-Source/    .dsl sources of the ACPI tables in EFI/OC/ACPI
docs/           Installation and reference guides
tools/          validate_efi.py, check_acpi_patches.py
.github/        CI validation, release workflow, Dependabot
```

## Versions

| Component | Version | Component | Version |
|---|---|---|---|
| OpenCore | 1.0.4 | AppleALC | 1.9.3 |
| Lilu | 1.7.0 | IntelMausi | 1.0.8 |
| VirtualSMC + SMCBatteryManager | 1.3.6 | VoodooPS2Controller | 2.3.7 |
| WhateverGreen | 1.6.9 | ECEnabler | 1.0.5 |
| BrightnessKeys | 1.0.3 | HibernationFixup | 1.5.3 (disabled) |

All binaries are byte-identical to the official releases. CI re-checks the OpenCore files on every push.

## Validation

On every push to `main` and every pull request, [CI](.github/workflows/validate-efi.yml):

- runs `ocvalidate` 1.0.4 (OpenCore release zip pinned by SHA-256);
- checks every file referenced by `config.plist`, kext load order and duplicates;
- compares the OpenCore binaries with the official release;
- decompiles the ACPI tables and compiles the sources;
- rejects any `config.plist` containing personal SMBIOS values.

Run the same checks locally after editing: see *Validating after any edit* in the [installation guide](docs/INSTALLATION-GUIDE.md).

## Original EFI

The EFI previously in this repository is preserved at the git tag [`original-efi`](https://github.com/underdoux/Thinkpad-L450-Hackintosh/tree/original-efi). Its `config.plist` uses a pre-OpenCore-0.7 format and does not boot with OpenCore 1.0.4. Why it was replaced: [EFI-CHANGELOG.md](docs/EFI-CHANGELOG.md).

## Credits

- [acidanthera](https://github.com/acidanthera): OpenCore, Lilu, WhateverGreen, AppleALC, VirtualSMC, VoodooPS2, IntelMausi, BrightnessKeys, HibernationFixup
- [1Revenger1](https://github.com/1Revenger1/ECEnabler): ECEnabler
- [Dortania](https://dortania.github.io/OpenCore-Install-Guide/): OpenCore Install Guide
- [CorpNewt](https://github.com/CorpNewt): ProperTree, GenSMBIOS, SSDTTime
- MacPeet: AppleALC ALC292 layout 15 · HackinDoge: L450 battery patch (SSDT-BATT)
- [jsassu20](https://github.com/jsassu20/Lenovo-T450-Catalina-OpenCore), [EchoEsprit](https://github.com/EchoEsprit/Hackintosh-Catalina-OpenCore-Lenovo-T450s-efi), [Sniki](https://www.tonymacx86.com/threads/guide-lenovo-thinkpad-t440s-using-clover-uefi-hotpatch.279492/), RehabMan and khronokernel, whose work the original configuration built on

## Disclaimer

Use at your own risk. Installing macOS on non-Apple hardware may violate Apple's macOS license agreement in your jurisdiction. This project is not affiliated with Apple or Lenovo.
