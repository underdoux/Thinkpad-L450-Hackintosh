# BIOS Settings — ThinkPad L450

Factory Lenovo BIOS (tested target: JDET69WW, version 1.31). No BIOS modification is needed or assumed.

Open the BIOS with **F1** at power-on (or press **Enter** at the Lenovo logo, then F1).
Save and exit with **F10**.

> If Windows uses **BitLocker**, suspend it first (`manage-bde -protectors -disable C:` in an admin terminal, or *Control Panel → BitLocker → Suspend protection*). Changing Secure Boot or TPM settings otherwise triggers a BitLocker recovery prompt.

## Required

| Menu → Item | Value | Why |
|---|---|---|
| Security → Secure Boot → Secure Boot | **Disabled** | OpenCore is not signed for UEFI Secure Boot. (Apple Secure Boot inside OpenCore stays on.) |
| Startup → UEFI/Legacy Boot | **UEFI Only** | OpenCore is a UEFI bootloader |
| Startup → CSM Support | **No** | Legacy option ROMs break the UEFI graphics handover |
| Config → USB → USB UEFI BIOS Support | **Enabled** | Lets the firmware boot the USB installer |

## Recommended

| Menu → Item | Value | Why |
|---|---|---|
| Config → USB → USB 3.0 Mode | Enabled | Routes ports to the xHCI controller |
| Config → Display → Total Graphics Memory | 512 MB | Same as the original tested setup. This is not the DVMT pre-allocation; that one is fixed by the firmware and handled by the framebuffer patches |
| Config → CPU → Intel Hyper-Threading Technology | Enabled | i5-5300U is 2 cores / 4 threads |
| Security → Virtualization → VT-x / VT-d | Enabled is fine | `DisableIoMapper` is set in the config, so VT-d does not need to be turned off |
| Security → Security Chip | Disabled (optional) | macOS ignores the TPM 1.2; disabling it avoids surprises. Suspend BitLocker first |
| Security → Memory Protection → Execution Prevention | Enabled | Standard |
| Restart → OS Optimized Defaults | Enabled | Matches the UEFI-only setup above |

## Optional

| Menu → Item | Value | Why |
|---|---|---|
| Config → Keyboard/Mouse → F1–F12 as Primary Function | Your choice | Affects whether Fn is needed for brightness/volume |
| Config → Keyboard/Mouse → Fn and Ctrl Key swap | Your choice | Puts Ctrl in the corner, closer to a Mac layout |
| Config → Network → Wake On LAN | Disabled | Avoids unexpected wakes |

Menu names can differ slightly between BIOS versions; look for the closest match.

## The boot menu

- **F12** at power-on opens the one-time boot menu. Use it to pick the USB installer, and to get back to **Windows Boot Manager** if OpenCore ever fails.
- The BIOS boot order is under **Startup → Boot**. After installing, see `POST-INSTALL.md` for making OpenCore the default.

## Checking after the change

Boot Windows once after changing the settings, to confirm it still starts (BitLocker resumed, if you suspended it).
