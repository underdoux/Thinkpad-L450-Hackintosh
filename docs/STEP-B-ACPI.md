# Step B — ACPI Fixes That Need Your DSDT

Some fixes in this EFI are **present but disabled**. Each one replaces or renames code in the laptop's ACPI tables (DSDT). If the rename doesn't match your BIOS exactly, the replacement table fails to load, or worse, duplicates firmware code. They are enabled only after a check against your own ACPI dump.

## What is waiting

| Pair (enable together) | Fixes | config.plist entries |
|---|---|---|
| `SSDT-DEVICES.aml` + 3 patches | Audio IRQ conflict (HPET/TIMR/RTC); adds ALS0, MCHC, SMBus device, AC `_PRW` | `ACPI → Add` SSDT-DEVICES; `ACPI → Patch` "HPET _CRS to XCRS", "TIMR IRQ 0", "RTC IRQ 8" |
| `SSDT-XOSI.aml` + 1 patch | Makes the firmware believe it runs Windows, enabling newer firmware code paths | SSDT-XOSI; patch "_OSI to XOSI" |
| `SSDT-BATT.aml` + 4 patches | Battery **fallback** if ECEnabler alone is not enough; lid-wake fix | SSDT-BATT; patches `\_WAK`, `_L0D`, `GBIF`, `GBST` |
| Brightness keys (if BrightnessKeys.kext does not work) | Maps Fn brightness keys through VoodooPS2 | Original SSDT-KBD + `_Q14`/`_Q15` renames (not included yet) |

All sources are in `ACPI-Source/`. Only the first two pairs are likely to be needed; the battery pair is a fallback.

## 1. Dump your ACPI tables (Windows)

1. Install Python 3 (<https://www.python.org/downloads/>, tick *Add python.exe to PATH*).
2. Download [SSDTTime](https://github.com/corpnewt/SSDTTime) (*Code → Download ZIP*), extract it, and run `SSDTTime.bat`.
3. Choose **"Dump the current system's ACPI tables"**. It downloads `iasl` and `acpidump` if needed.
4. The tables are written to `SSDTTime/Results/ACPI/`: `DSDT.aml` and several `SSDT-*.aml`.

The dump contains no personal data. It is the firmware's ACPI code for this laptop model and BIOS version.

## 2. First automatic check

From the release (or repository) folder:

```
python3 -I tools/check_acpi_patches.py EFI/OC/config.plist <SSDTTime>/Results/ACPI/*.aml
```

For each rename it shows how often the pattern occurs in your tables:

| Result | Meaning |
|---|---|
| `OK (unique)` | Matches exactly one place: a candidate to enable |
| `OK (N matches; normal for a name rename)` | Expected for `_OSI` and `EHC1`, which are used in many places |
| `REVIEW` | A method pattern matched more than once; needs a manual look |
| `NO MATCH` | Your BIOS differs: **keep this patch and its SSDT disabled** |

A match is necessary but **not sufficient**. The SSDT that replaces the renamed code must also match what your DSDT does. That is the second step below.

## 3. Manual review (send the dump)

Share the `Results/ACPI` folder (for example in a GitHub issue or a private message). The review:

1. Decompiles the DSDT (`iasl -d DSDT.aml`).
2. Compares the original `_WAK`, `_L0D`, `GBIF` and `GBST` with the versions in `SSDT-BATT.dsl`. These are full copies of the original owner's BIOS code, and they must match yours apart from the intended changes.
3. Checks how `_Q14`/`_Q15` (brightness keys) notify the system, and whether BrightnessKeys.kext can handle them.
4. Checks the HPET `_CRS` method and the IRQ resources (`IRQNoFlags {0}` / `{8}`) for the audio fix, or generates a matched fix with SSDTTime's `FixHPET`.
5. Confirms the device paths used by the SSDTs: `_SB.PCI0.LPC.EC`, `LPC.KBD`, `PCI0.VID`, `LPC.HPET`, `PCI0.SMBU`.

Each pair that passes is then enabled **as a pair**, validated, and released as a new version.

## Rules

- Never enable an SSDT from this list without its patches, or patches without their SSDT.
- Enable and test one pair at a time.
- Keep a USB with the last working EFI.
- OpenCore applies `ACPI → Patch` **before** `ACPI → Add`, so renames only change the firmware tables, never the SSDTs added by OpenCore.
