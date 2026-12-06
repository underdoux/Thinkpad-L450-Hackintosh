# EFI Changelog — ThinkPad L450 OpenCore EFI

Baseline: the repository's original `EFI/` at commit `8a0571a`, preserved as git tag `original-efi`.

## 2026-12-06 — Step A (baseline, static validation only)

Not yet booted on hardware.

### Why a rebuild instead of an edit

The original `config.plist` used the pre-OpenCore-0.7 format. `ocvalidate` 1.0.4 reported 58 errors, among them:

- `UEFI/Drivers` entries were plain strings, so **OpenRuntime.efi was never loaded** and OpenCore could not boot macOS.
- `Kernel/Block` had the wrong type, and about 40 required keys were missing.

The new `config.plist` was generated from the official OpenCore 1.0.4 `Sample.plist`, then only the settings below were changed.
`ocvalidate` 1.0.4 now reports **no issues**.

### Binaries (unchanged versions, verified)

| File | Version | Provenance |
|---|---|---|
| OpenCore.efi, BOOTx64.efi, OpenRuntime, OpenHfsPlus, ResetNvramEntry, OpenShell | OpenCore 1.0.4 RELEASE | Byte-identical to the official release zip |
| Lilu, VirtualSMC, SMCBatteryManager, WhateverGreen, VoodooPS2Controller, BrightnessKeys, ECEnabler, HibernationFixup | 1.7.0 / 1.3.6 / 1.3.6 / 1.6.9 / 2.3.7 / 1.0.3 / 1.0.5 / 1.5.3 | Copied from original EFI; byte-identical to official releases |

### Added

| Item | Reason |
|---|---|
| AppleALC 1.9.3 | Required for ALC292 audio; was missing. Same release wave as Lilu 1.7.0. Zip SHA-256 `c1400719be7b30bcbc0f1fc03b3374e604898a1bb4e5df302b74001f523b7923` |
| IntelMausi 1.0.8 | Required for I218-LM (8086:15A2) Ethernet; was missing. Zip SHA-256 `cc02ea7e972ead536a51e5f6725e79f121026dbf36a766e97044ef2483fd29bc` |
| `SSDT-KBD-L450.aml` (+ source in `ACPI-Source/`) | The original SSDT-KBD redefined `_Q14`/`_Q15`, which already exist in the DSDT, without renames, so the whole table failed to load. The new table keeps everything else (ClickPad profile, RMCF) and drops only those two methods. Compiled with iasl 20230628: 0 errors, 0 warnings |
| `ResetNvramEntry.efi` loaded | `Misc/Security/AllowNvramReset` no longer exists in 1.0.4; this driver provides the Reset NVRAM entry |
| `tools/validate_efi.py` | Repeatable file, load-order and duplicate checks |

### Kernel / Add (load order)

Lilu → VirtualSMC → SMCBatteryManager → ECEnabler → WhateverGreen → AppleALC → IntelMausi → VoodooPS2Controller → VoodooInput → VoodooPS2Keyboard → VoodooPS2Trackpad → BrightnessKeys → HibernationFixup (disabled).

Changes from the original:

- The VoodooPS2 plug-ins (VoodooInput, Keyboard, Trackpad) are now listed. Previously only the controller was, so there was no keyboard or touchpad.
- SMCBatteryManager, ECEnabler and BrightnessKeys were on disk but not loaded; they are now enabled.
- VoodooPS2Mouse is not loaded; the Trackpad plug-in handles the TrackPoint.

### DeviceProperties

| Device | Change | Reason |
|---|---|---|
| iGPU | Path `PciRoot(0x0)/Pci(0x02,0x0)` → `PciRoot(0x0)/Pci(0x2,0x0)` | ocvalidate flagged the original path as malformed |
| iGPU | Removed `device-id 26160000` | HD 5500 (0x1616) is natively supported; the spoof was unnecessary |
| iGPU | Added `framebuffer-fbmem 00009000` | Pairs with `framebuffer-stolenmem` for a 32 MB DVMT (factory BIOS cannot change DVMT) |
| iGPU | Kept `AAPL,ig-platform-id 06002616`, `framebuffer-patch-enable`, `framebuffer-stolenmem 00003001` | Standard Broadwell laptop values |
| HDA `PciRoot(0x0)/Pci(0x1b,0x0)` | Added `layout-id 15` | ALC292 has no layout 17 |

### ACPI

| Item | State | Reason |
|---|---|---|
| SSDT-PNLF | Enabled | Backlight |
| SSDT-KBD-L450 | Enabled | See above |
| Patch `EHC1 → EH01` | Enabled | EHCI 8086:9CA6 exists on this unit |
| SSDT-XOSI + `_OSI → XOSI` | Disabled (Step B) | Changes firmware code paths; verify against the DSDT first |
| SSDT-DEVICES + HPET `_CRS`/TIMR/RTC patches | Disabled (Step B) | `_CRS` override needs the rename to match this BIOS exactly |
| SSDT-BATT + `_WAK`/`_L0D`/`GBIF`/`GBST` renames | Disabled (fallback only) | Contains full copies of DSDT methods from another BIOS; ECEnabler is tried first |
| SSDT-UIAC, `XHCI → XHC_` | Removed | Only useful with USBInjectAll, which is not present |
| `ssdt_data.aml` | Removed | CPUFriend data generated for another machine; CPUFriend not present |

OpenCore applies `ACPI/Patch` **before** `ACPI/Add`, so renames never touch the injected SSDTs (verified in OpenCorePkg 1.0.4 `OpenCoreAcpi.c`).

### Quirks and settings

| Setting | Old → New | Reason |
|---|---|---|
| Booter `SyncRuntimePermissions` | true → false | Broadwell profile (also what commit `13def2d` used) |
| Kernel `AppleCpuPmCfgLock` | true → false | Ivy Bridge and older only |
| Misc `SecureBootModel` | j137 → Default | Current recommendation; keeps Apple Secure Boot on and matches the SMBIOS |
| Misc `PickerMode` | External → Builtin | The `Resources/` folder needed by OpenCanopy was missing |
| Misc `HideAuxiliary` | false → true | Tools and Reset NVRAM appear after pressing Space |
| Misc Tools | none → OpenShell | Recovery shell |
| UEFI `UIScale` | NVRAM 01 → `UEFI/Output/UIScale 1` | Key moved in newer OpenCore; 1366×768 panel |
| NVRAM `boot-args` | removed `alcid=17` | Layout set via DeviceProperties |
| PlatformInfo | Owner's serial/MLB/UUID/ROM → OpenCore sample placeholders | Original values were the repository owner's and are public. Each user generates their own (`SMBIOS-GUIDE.md`) |

Unchanged on purpose: `AppleXcpmCfgLock`, `DisableIoMapper`, `ThirdPartyDrives`, `IgnoreInvalidFlexRatio`, `ReleaseUsbOwnership`, SIP fully enabled (`csr-active-config 00000000`), `-v keepsyms=1 debug=0x100` for the first boots.

### Not copied from the original EFI

43 unused drivers (network boot, Ext4, NTFS, OpenCanopy, …), 14 unused tools, `SSDT-UIAC.aml`, `ssdt_data.aml`, `SSDT-KBD.aml`. They remain available in the `original-efi` tag.

### Validation run

| Check | Result |
|---|---|
| `ocvalidate` 1.0.4 | No issues found |
| `tools/validate_efi.py` | 0 errors, 0 warnings |
| File provenance (42 files) | 0 mismatches against verified sources |
| AML decompile (5 tables) | All succeed |
| Owner SMBIOS reuse | None |

## 2026-12-06 — Step B preparation

- Added `tools/check_acpi_patches.py`: counts each `ACPI/Patch` Find pattern in the dumped ACPI tables (honouring `TableSignature`, `OemTableId` and `TableLength`) and flags renames with no match. Tested against `SSDT-BATT.aml` as a stand-in table; no real DSDT checked yet.
- No change to `config.plist`.

## 2026-12-06 — Repository publishing (v0.1.0)

- `config.plist` ships with OpenCore sample placeholder SMBIOS values; personal values must not be committed.
- Added `.github/workflows/validate-efi.yml`: on every push and pull request it runs ocvalidate 1.0.4 (release zip pinned by SHA-256), `validate_efi.py`, an OpenCore binary provenance check, an AML decompile check, an `SSDT-KBD-L450.dsl` compile check, a Python syntax check of the tools, and a guard that rejects non-placeholder SMBIOS values.
- Added `.github/workflows/release.yml`: on a `v*` tag it re-runs validation, then publishes the EFI and documentation as a zip (with SHA-256) to a GitHub pre-release.
- Added `.github/dependabot.yml`: weekly updates for the GitHub Actions used by the workflows. Kexts and OpenCore are not tracked by Dependabot; update them manually and re-run validation.

## 2026-12-06 — v0.2.0: repository layout and installation docs

- This EFI now **replaces** the original on `main`. The repository root holds `EFI/` (the folder that goes on the USB), `docs/`, `ACPI-Source/` and `tools/`. The old `EFI/` and `Misc/` were removed from `main` and are preserved at git tag `original-efi`. No backup copies are kept in the repository.
- EFI contents are unchanged from v0.1.0 (same `config.plist`, kexts, ACPI tables and binaries).
- README rewritten. New guides: `BIOS-SETTINGS.md`, `CREATE-USB.md`, `SMBIOS-GUIDE.md`, `POST-INSTALL.md`, `TESTING-CHECKLIST.md`, `STEP-B-ACPI.md`, `FAQ.md`. `INSTALLATION-GUIDE.md` is now the step-by-step walkthrough that links to them.
- The release zip contains `EFI/`, `docs/`, `ACPI-Source/`, `tools/`, `README.md` and `LICENSE`.

## Planned — Step B (needs DSDT from this laptop)

- Check each disabled rename's `Find` bytes against the DSDT dump; enable only exact, unique matches.
- Decide HPET/IRQ fix (SSDTTime `FixHPET` output vs `SSDT-DEVICES`).
- Decide brightness keys path (BrightnessKeys only vs `_Q14`/`_Q15` renames + original SSDT-KBD).
- USB port map on this unit.
